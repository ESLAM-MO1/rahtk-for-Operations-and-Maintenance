"use server";

import { z } from "zod";
import { db } from "@/lib/db";
import { reference } from "@/lib/reference";
import { getSessionUser } from "@/lib/session";
import { startCardPayment } from "@/modules/payments/actions";
import { notifyOrderCreated } from "@/lib/mail";

export type PackageOrderState = {
  ok: boolean;
  url?: string;
  number?: string;
  message?: string;
};

const schema = z.object({
  packageId: z.string().min(1),
  name: z.string().trim().min(3, "الاسم 3 أحرف على الأقل"),
  phone: z.string().trim().min(9, "أدخل رقم جوال صحيح"),
  email: z.string().trim().toLowerCase().email("أدخل بريداً إلكترونياً صحيحاً"),
  city: z.string().trim().min(2, "اكتب المدينة"),
  district: z.string().trim().min(2, "اكتب الحي"),
  street: z.string().trim().min(3, "اكتب الشارع"),
});

export async function orderPackageWithCard(input: z.input<typeof schema>): Promise<PackageOrderState> {
  const parsed = schema.safeParse(input);
  if (!parsed.success) {
    return { ok: false, message: parsed.error.issues[0]?.message ?? "تحقق من البيانات" };
  }
  const data = parsed.data;

  const pkg = await db.package.findUnique({
    where: { id: data.packageId },
    include: { items: { include: { product: true, variant: true } } },
  });
  if (!pkg || !pkg.isActive) return { ok: false, message: "الباقة غير متاحة حالياً" };
  if (pkg.items.length === 0) return { ok: false, message: "لا توجد منتجات في هذه الباقة" };

  const resolved: { variantId: string; productName: string; qty: number }[] = [];
  for (const row of pkg.items) {
    const variant =
      row.variant ??
      (await db.variant.findFirst({ where: { productId: row.productId }, orderBy: { stock: "desc" } }));
    if (!variant) return { ok: false, message: `تعذر تجهيز منتج ${row.product.nameAr}` };
    resolved.push({ variantId: variant.id, productName: row.product.nameAr, qty: row.qty });
  }

  const totalQty = resolved.reduce((sum, row) => sum + row.qty, 0);
  let allocated = 0;
  const itemsData = resolved.map((row, index) => {
    const lineTotal =
      index === resolved.length - 1 ? pkg.price - allocated : Math.round((pkg.price * row.qty) / totalQty);
    allocated += lineTotal;
    return {
      variantId: row.variantId,
      nameAr: row.productName,
      qty: row.qty,
      unitPrice: Math.max(0, Math.round(lineTotal / row.qty)),
      lineTotal,
    };
  });

  const user = await getSessionUser();
  let number = "";

  try {
    await db.$transaction(async (tx) => {
      for (const row of resolved) {
        const updated = await tx.variant.updateMany({
          where: { id: row.variantId, stock: { gte: row.qty } },
          data: { stock: { decrement: row.qty } },
        });
        if (updated.count === 0) throw new Error("OUT_OF_STOCK");
      }

      number = reference("RTK");
      await tx.order.create({
        data: {
          number,
          userId: user?.id ?? null,
          status: "pending",
          paymentMethod: "card",
          paymentStatus: "unpaid",
          subtotal: pkg.price,
          shipping: 0,
          vat: 0,
          total: pkg.price,
          note: `باقة: ${pkg.nameAr}`,
          addressSnapshot: {
            name: data.name,
            phone: data.phone,
            email: data.email,
            city: data.city,
            district: data.district,
            street: data.street,
            details: "",
          },
          items: { create: itemsData },
        },
      });
    });
  } catch {
    return { ok: false, message: "بعض المنتجات غير متوفرة حالياً، حاول لاحقاً" };
  }

  const payment = await startCardPayment(number);
  if (!payment.ok || !payment.url) {
    return { ok: false, message: payment.message ?? "تعذر بدء الدفع" };
  }

  await notifyOrderCreated({
    to: data.email,
    number,
    total: pkg.price,
    paymentMethodLabel: "دفع إلكتروني",
    isOnline: true,
  });

  return { ok: true, url: payment.url, number };
}
