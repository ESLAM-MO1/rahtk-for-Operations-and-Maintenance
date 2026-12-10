"use server";

import { createHmac } from "node:crypto";
import { revalidatePath } from "next/cache";
import { redirect } from "next/navigation";
import { db } from "@/lib/db";
import { env } from "@/lib/env";
import { getContactInfo } from "@/modules/content/queries";
import { requireAdmin } from "@/lib/session";
import { notifyAdmins } from "@/modules/notifications/create";
import { formatNationalAddress, normalizeAddressSnapshot } from "@/lib/national-address";

type ShippingResult = {
  ok: boolean;
  tracking_code?: string;
  reference?: string;
  duplicate?: boolean;
  error?: { code: string; message: string; fields?: Record<string, string> };
};

function text(value: unknown): string {
  return typeof value === "string" ? value.trim() : "";
}

/**
 * Admin: push one factory order into منصة شحن راحتك.
 * The request is HMAC-signed; the shipping side is idempotent by order number.
 */
export async function sendOrderToShippingAction(formData: FormData) {
  const admin = await requireAdmin();
  const orderId = String(formData.get("orderId") ?? "");
  if (!orderId) redirect("/admin/orders?shipping_error=missing_order");

  const order = await db.order.findUnique({
    where: { id: orderId },
    include: {
      items: true,
      user: { select: { name: true, phone: true, email: true } },
      dispatches: true,
    },
  });
  if (!order) redirect("/admin/orders?shipping_error=not_found");

  const existing = order.dispatches[0];
  if (existing) redirect(`/admin/orders?shipping_sent=${encodeURIComponent(existing.trackingCode)}`);

  if (!env.SHIPPING_API_URL || !env.SHIPPING_PARTNER_SECRET) {
    redirect("/admin/orders?shipping_error=not_configured");
  }

  const snapshot = normalizeAddressSnapshot(order.addressSnapshot);
  const recipientName = text(snapshot.name) || order.user?.name || "عميل راحتك";
  const recipientPhone = text(snapshot.phone) || order.user?.phone || "";
  const recipientEmail = text(snapshot.email) || order.user?.email || "";
  const nationalText = formatNationalAddress(snapshot);
  const recipientAddress =
    nationalText !== "—"
      ? nationalText
      : [text(snapshot.city), text(snapshot.district), text(snapshot.street), text(snapshot.details)]
          .filter(Boolean)
          .join("، ");

  if (!recipientPhone || recipientAddress.length < 5) {
    redirect("/admin/orders?shipping_error=bad_address");
  }

  const itemsSummary = order.items
    .map((item) => `${item.nameAr} × ${item.qty}`)
    .join("، ");

  const contact = await getContactInfo();
  const payload = {
    reference: order.number,
    sender_name: "مصنع راحتك",
    sender_phone: `+${contact.whatsapp.replace(/^\+/, "")}`,
    sender_address: "الرياض، المملكة العربية السعودية",
    email: recipientEmail,
    recipient_name: recipientName,
    recipient_phone: recipientPhone,
    recipient_address: recipientAddress,
    price: String(Math.round(order.total / 100)),
    weight: "1",
    note: `طلب مصنع راحتك ${order.number}${itemsSummary ? ` — ${itemsSummary}` : ""}`,
  };

  const body = JSON.stringify(payload);
  const timestamp = String(Math.floor(Date.now() / 1000));
  const signature = createHmac("sha256", env.SHIPPING_PARTNER_SECRET)
    .update(`POST\n/partner/orders\n${timestamp}\n${body}`)
    .digest("hex");

  let result: ShippingResult;
  try {
    const response = await fetch(`${env.SHIPPING_API_URL.replace(/\/$/, "")}/partner/orders`, {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        Accept: "application/json",
        "X-Partner": "rahtk-factory",
        "X-Timestamp": timestamp,
        "X-Signature": signature,
      },
      body,
      cache: "no-store",
      signal: AbortSignal.timeout(20000),
    });
    result = (await response.json()) as ShippingResult;
    if (!response.ok || !result.ok) throw new Error(result.error?.code ?? "shipping_failed");
  } catch (error) {
    console.error(`[shipping] failed to dispatch ${order.number}:`, error);
    redirect(`/admin/orders?shipping_error=${encodeURIComponent(error instanceof Error ? error.message : "failed")}`);
  }

  await db.shippingDispatch.create({
    data: {
      orderId: order.id,
      trackingCode: result.tracking_code ?? "",
      status: "sent",
      response: result as unknown as object,
    },
  });

  await notifyAdmins({
    title: "تم إرسال طلب لشحن راحتك",
    body: `${order.number} — رقم التتبع ${result.tracking_code}${result.duplicate ? " (مُرسل مسبقاً)" : ""}`,
    href: `/admin/orders?shipping=${result.tracking_code ?? ""}`,
    kind: "order",
  });

  revalidatePath("/admin/orders");
  redirect(`/admin/orders?shipping_sent=${encodeURIComponent(result.tracking_code ?? "")}`);
}
