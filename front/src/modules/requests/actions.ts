"use server";

import { z } from "zod";
import { db } from "@/lib/db";
import { commerce } from "@/lib/env";
import { getContactInfo } from "@/modules/content/queries";
import { reference } from "@/lib/reference";
import { getSessionUser } from "@/lib/session";
import { PLACE_TYPES, SERVICE_KINDS, PAYMENT_METHODS } from "@/lib/options";
import { ENTITY_TYPES } from "@/lib/labels";
import { normalizePhone, phonePattern } from "@/lib/phone";
import { notifyOrderCreated } from "@/lib/mail";
import { HALALAS_PER_POINT } from "@/lib/points";
import {
  nationalAddressSchema,
  optionalNationalAddressSchema,
  readNationalAddress,
  formatNationalAddress,
} from "@/lib/national-address";
import { notifyCustomer } from "@/modules/notifications/create";

export type FormState = {
  ok: boolean;
  message?: string;
};

const phone = z.string().trim().regex(phonePattern, "أدخل رقم جوال صحيح مع كود البلاد");

const quoteSchema = z.object({
  contactName: z.string().trim().min(3, "الاسم 3 أحرف على الأقل"),
  phone,
  email: z.string().trim().email("أدخل بريداً إلكترونياً صحيحاً").optional().or(z.literal("")),
  company: z.string().trim().optional(),
  placeType: z.enum(ENTITY_TYPES),
  entityName: z.string().trim().optional(),
  crNumber: z.string().trim().optional(),
  address: optionalNationalAddressSchema,
  duration: z.string().trim().optional(),
  note: z.string().trim().optional(),
});

export async function submitQuote(_state: FormState, formData: FormData): Promise<FormState> {
  const parsed = quoteSchema.safeParse({
    contactName: formData.get("contactName") ?? "",
    phone: normalizePhone(formData.get("phone"), formData.get("phone-local")),
    email: formData.get("email") ?? "",
    company: formData.get("company") ?? "",
    placeType: formData.get("placeType") ?? "company",
    entityName: formData.get("entityName") ?? "",
    crNumber: formData.get("crNumber") ?? "",
    address: readNationalAddress(formData),
    duration: formData.get("duration") ?? "",
    note: formData.get("note") ?? "",
  });

  if (!parsed.success) {
    return { ok: false, message: parsed.error.issues[0]?.message ?? "تحقق من البيانات" };
  }

  const user = await getSessionUser();
  const company = parsed.data.company ? `الجهة: ${parsed.data.company}\n` : "";
  const note = `${company}${parsed.data.note ?? ""}`.trim();
  const addr = parsed.data.address;

  const quote = await db.quote.create({
    data: {
      number: reference("QT"),
      contactName: parsed.data.contactName,
      phone: parsed.data.phone,
      email: parsed.data.email || null,
      placeType: parsed.data.placeType,
      entityName: parsed.data.entityName || parsed.data.company || null,
      crNumber: parsed.data.crNumber || null,
      city: addr.city || null,
      district: addr.district || null,
      street: addr.street || null,
      buildingNumber: addr.buildingNumber || null,
      postalCode: addr.postalCode || null,
      additionalNumber: addr.additionalNumber || null,
      shortAddress: addr.shortAddress || null,
      address: formatNationalAddress(addr) === "—" ? null : formatNationalAddress(addr),
      duration: parsed.data.duration || null,
      note: note || null,
      userId: user?.id ?? null,
    },
  });

  return {
    ok: true,
    message: `تم استلام طلبك برقم ${quote.number}. فريق المبيعات يرد عليك خلال يوم عمل.`,
  };
}

const serviceSchema = z.object({
  kind: z.enum(SERVICE_KINDS),
  placeType: z.enum(PLACE_TYPES),
  name: z.string().trim().min(3, "الاسم 3 أحرف على الأقل"),
  phone,
  address: nationalAddressSchema,
  preferredAt: z.string().optional(),
  note: z.string().trim().optional(),
});

export async function submitServiceRequest(_state: FormState, formData: FormData): Promise<FormState> {
  const parsed = serviceSchema.safeParse({
    kind: formData.get("kind") ?? "",
    placeType: formData.get("placeType") ?? "",
    name: formData.get("name") ?? "",
    phone: normalizePhone(formData.get("phone"), formData.get("phone-local")),
    address: readNationalAddress(formData),
    preferredAt: formData.get("preferredAt") ?? "",
    note: formData.get("note") ?? "",
  });

  if (!parsed.success) {
    return { ok: false, message: parsed.error.issues[0]?.message ?? "تحقق من البيانات" };
  }

  const preferredAt = parsed.data.preferredAt ? new Date(parsed.data.preferredAt) : null;

  const addr = parsed.data.address;
  await db.serviceRequest.create({
    data: {
      kind: parsed.data.kind,
      placeType: parsed.data.placeType,
      name: parsed.data.name,
      phone: parsed.data.phone,
      city: addr.city,
      district: addr.district,
      street: addr.street,
      buildingNumber: addr.buildingNumber,
      postalCode: addr.postalCode,
      additionalNumber: addr.additionalNumber || null,
      shortAddress: addr.shortAddress,
      preferredAt: preferredAt && !Number.isNaN(preferredAt.getTime()) ? preferredAt : null,
      note: parsed.data.note || null,
    },
  });

  return { ok: true, message: "وصلنا طلبك. منسق الخدمة بيتواصل معك لتأكيد الموعد." };
}

const contactSchema = z.object({
  name: z.string().trim().min(3, "الاسم 3 أحرف على الأقل"),
  phone,
  email: z.string().trim().email("بريد إلكتروني غير صحيح").optional().or(z.literal("")),
  message: z.string().trim().min(5, "اكتب رسالتك"),
});

export async function submitContact(_state: FormState, formData: FormData): Promise<FormState> {
  const parsed = contactSchema.safeParse({
    name: formData.get("name") ?? "",
    phone: normalizePhone(formData.get("phone"), formData.get("phone-local")),
    email: formData.get("email") ?? "",
    message: formData.get("message") ?? "",
  });

  if (!parsed.success) {
    return { ok: false, message: parsed.error.issues[0]?.message ?? "تحقق من البيانات" };
  }

  await db.lead.create({
    data: {
      name: parsed.data.name,
      phone: parsed.data.phone,
      email: parsed.data.email || null,
      message: parsed.data.message,
      source: "contact",
    },
  });

  return { ok: true, message: "تم إرسال رسالتك، وبنرد عليك في أقرب وقت." };
}

const orderSchema = z.object({
  name: z.string().trim().min(3, "الاسم 3 أحرف على الأقل"),
  phone,
  email: z.string().trim().toLowerCase().email("أدخل بريداً إلكترونياً صحيحاً"),
  address: nationalAddressSchema,
  note: z.string().trim().optional(),
  paymentMethod: z.enum(PAYMENT_METHODS),
  pointsToUse: z.coerce.number().int().min(0).max(100000).default(0),
  items: z.array(z.object({ variantId: z.string().min(1), qty: z.number().int().positive().max(50) })).min(1, "السلة فاضية"),
});

export type OrderState = {
  ok: boolean;
  message?: string;
  number?: string;
};

export async function placeOrder(input: z.input<typeof orderSchema>): Promise<OrderState> {
  const parsed = orderSchema.safeParse(input);
  if (!parsed.success) {
    return { ok: false, message: parsed.error.issues[0]?.message ?? "تحقق من البيانات" };
  }

  const data = parsed.data;
  const ids = [...new Set(data.items.map((item) => item.variantId))];
  const variants = await db.variant.findMany({
    where: { id: { in: ids } },
    include: { product: { select: { nameAr: true, slug: true, isActive: true } } },
  });

  const lines = data.items.map((item) => {
    const variant = variants.find((row) => row.id === item.variantId);
    if (!variant || !variant.product.isActive) throw new Error("INVALID_ITEM");
    return { variant, qty: item.qty, lineTotal: variant.retailPrice * item.qty };
  });

  const subtotal = lines.reduce((sum, line) => sum + line.lineTotal, 0);
  const shipping = subtotal >= commerce.freeShippingThreshold ? 0 : commerce.shippingFlat;
  const vat = Math.round((subtotal * commerce.vatRate) / (100 + commerce.vatRate));
  const total = subtotal + shipping;
  const user = await getSessionUser();

  let usePoints = data.pointsToUse;
  if (usePoints > 0 && !user) {
    return { ok: false, message: "سجّل الدخول في حسابك لاستخدام نقاطك." };
  }
  const balance = user
    ? (await db.pointEntry.aggregate({ where: { userId: user.id }, _sum: { delta: true } }))._sum.delta ?? 0
    : 0;
  usePoints = Math.max(0, Math.min(usePoints, balance, Math.floor(total / HALALAS_PER_POINT)));
  const discount = usePoints * HALALAS_PER_POINT;
  const payable = total - discount;

  let orderNumber = "";

  try {
    await db.$transaction(async (tx) => {
    for (const line of lines) {
      const updated = await tx.variant.updateMany({
        where: { id: line.variant.id, stock: { gte: line.qty } },
        data: { stock: { decrement: line.qty } },
      });
      if (updated.count === 0) throw new Error(`OUT_OF_STOCK:${line.variant.product.nameAr}`);
    }

    orderNumber = reference("RTK");
    const createdOrder = await tx.order.create({
      data: {
        number: orderNumber,
        userId: user?.id ?? null,
        status: "pending",
        paymentMethod: data.paymentMethod,
        subtotal,
        shipping,
        vat,
        discount,
        total: payable,
        note: data.note || null,
        addressSnapshot: {
          name: data.name,
          phone: data.phone,
          email: data.email,
          ...data.address,
          details: formatNationalAddress(data.address),
        },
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

    if (usePoints > 0 && user) {
      const current = await tx.pointEntry.aggregate({ where: { userId: user.id }, _sum: { delta: true } });
      if ((current._sum.delta ?? 0) < usePoints) throw new Error("INSUFFICIENT_POINTS");
      await tx.pointEntry.create({
        data: {
          userId: user.id,
          delta: -usePoints,
          reason: "order-redemption",
          orderId: createdOrder.id,
        },
      });
    }
    });
  } catch (error) {
    const message = error instanceof Error ? error.message : "";
    if (message.startsWith("OUT_OF_STOCK")) {
      return { ok: false, message: "أحد المنتجات نفد من المخزون، قلّل الكمية وحاول مرة أخرى." };
    }
    if (message === "INSUFFICIENT_POINTS") {
      return { ok: false, message: "تغيّر رصيد نقاطك أثناء الطلب، حاول مرة أخرى." };
    }
    throw error;
  }

  await notifyOrderCreated({
    to: data.email,
    number: orderNumber,
    total: payable,
    paymentMethodLabel:
      data.paymentMethod === "card" ? "دفع إلكتروني" : data.paymentMethod === "transfer" ? "تحويل بنكي" : "الدفع عند الاستلام",
    isOnline: data.paymentMethod === "card",
  });

  if (usePoints > 0 && user) {
    await notifyCustomer(user.id, {
      title: `استخدمت ${usePoints} نقطة في طلبك`,
      body: `خصم ${usePoints} ر.س على الطلب ${orderNumber} — رصيدك المتبقي ${balance - usePoints} نقطة.`,
      href: "/account",
      kind: "success",
    });
  }

  return {
    ok: true,
    number: orderNumber,
    message: `تم تأكيد طلبك برقم ${orderNumber}.${usePoints > 0 ? ` خُصم ${usePoints} ر.س مقابل ${usePoints} نقطة.` : ""} بنتواصل معك لتأكيد التوصيل.`,
  };
}

export async function submitPackageOrder(packageId: string) {
  const item = await db.package.findUnique({ where: { id: packageId } });
  if (!item) return { ok: false, message: "الباقة غير موجودة" };
  const contact = await getContactInfo();
  return {
    ok: true,
    whatsapp: `https://wa.me/${contact.whatsapp}?text=${encodeURIComponent(`أرغب بطلب ${item.nameAr}`)}`,
  };
}
