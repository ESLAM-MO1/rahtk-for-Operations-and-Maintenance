import "server-only";
import { db } from "@/lib/db";
import { commerce } from "@/lib/env";
import { reference } from "@/lib/reference";
import { formatNationalAddress } from "@/lib/national-address";

export type RenewalSummary = {
  processed: number;
  orders: string[];
  skipped: number;
};

function addMonth(date: Date) {
  const next = new Date(date);
  next.setMonth(next.getMonth() + 1);
  return next;
}

// Runs one renewal cycle: every active subscription past its nextRunAt gets a
// new order at the subscription price, then moves to the next month. Skipped
// cycles are not charged retroactively; the date just fast-forwards.
export async function runSubscriptionRenewals(now = new Date()): Promise<RenewalSummary> {
  const due = await db.subscription.findMany({
    where: { status: "active", nextRunAt: { lte: now } },
    include: {
      package: { include: { items: { include: { variant: { include: { product: true } } } } } },
      user: { include: { addresses: { where: { isDefault: true }, take: 1 } } },
    },
  });

  const summary: RenewalSummary = { processed: 0, orders: [], skipped: 0 };

  for (const sub of due) {
    const lines = sub.package.items
      .filter((item) => item.variant && item.variant.product.isActive)
      .map((item) => ({
        variant: item.variant!,
        qty: item.qty,
        lineTotal: item.variant!.retailPrice * item.qty,
      }));
    if (lines.length === 0) {
      summary.skipped++;
      continue;
    }

    const subtotal = lines.reduce((sum, line) => sum + line.lineTotal, 0);
    const discount = Math.max(0, subtotal - sub.price);
    const shipping = 0;
    const total = subtotal - discount + shipping;
    const vat = Math.round((total * commerce.vatRate) / (100 + commerce.vatRate));

    const address = sub.user.addresses[0];
    const national = address
      ? {
          city: address.city,
          district: address.district,
          street: address.street,
          buildingNumber: address.buildingNumber ?? "",
          postalCode: address.postalCode ?? "",
          additionalNumber: address.additionalNumber ?? "",
          shortAddress: address.shortAddress ?? "",
        }
      : null;
    const nationalText = national ? formatNationalAddress(national) : "—";
    const addressSnapshot = address && national
      ? {
          name: sub.user.name,
          phone: address.phone,
          ...national,
          details: nationalText === "—" ? (address.details ?? "") : nationalText,
        }
      : {
          name: sub.user.name,
          phone: sub.user.phone,
          city: "",
          district: "",
          street: "",
          buildingNumber: "",
          postalCode: "",
          additionalNumber: "",
          shortAddress: "",
          details: "عنوان الاشتراك — يؤكده الفريق قبل الشحن",
        };

    try {
      const orderNumber = await db.$transaction(async (tx) => {
        for (const line of lines) {
          const updated = await tx.variant.updateMany({
            where: { id: line.variant.id, stock: { gte: line.qty } },
            data: { stock: { decrement: line.qty } },
          });
          if (updated.count === 0) throw new Error(`OUT_OF_STOCK:${line.variant.product.nameAr}`);
        }

        const number = reference("RTK");
        await tx.order.create({
          data: {
            number,
            userId: sub.userId,
            status: "pending",
            paymentMethod: "subscription",
            subtotal,
            discount,
            shipping,
            vat,
            total,
            note: `شحنة الاشتراك الشهري — ${sub.package.nameAr}`,
            addressSnapshot,
            items: {
              create: lines.map((line) => ({
                variantId: line.variant.id,
                nameAr: line.variant.product.nameAr,
                qty: line.qty,
                unitPrice: line.variant.retailPrice,
                lineTotal: line.lineTotal,
              })),
            },
          },
        });
        return number;
      });

      let next = addMonth(sub.nextRunAt);
      while (next <= now) next = addMonth(next);
      await db.subscription.update({ where: { id: sub.id }, data: { nextRunAt: next } });

      summary.processed++;
      summary.orders.push(orderNumber);
    } catch {
      // Out of stock or write conflict: leave nextRunAt so the next run retries
      summary.skipped++;
    }
  }

  return summary;
}
