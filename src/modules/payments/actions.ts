"use server";

import { db } from "@/lib/db";
import { env } from "@/lib/env";

export type PaymentState = {
  ok: boolean;
  url?: string;
  message?: string;
};

export async function startCardPayment(orderNumber: string): Promise<PaymentState> {
  const order = await db.order.findUnique({
    where: { number: orderNumber },
    select: { id: true, total: true, paymentMethod: true, paymentStatus: true },
  });

  if (!order || order.paymentMethod !== "card") {
    return { ok: false, message: "الطلب غير صالح للدفع الإلكتروني" };
  }
  if (order.paymentStatus === "paid") {
    return { ok: false, message: "تم دفع هذا الطلب بالفعل" };
  }

  const key = env.PAYMENT_MOYASAR_SECRET_KEY;
  if (!key) {
    return { ok: false, message: "بوابة الدفع غير مُفعّلة حالياً — تواصل معنا" };
  }

  const callbackUrl = `${env.APP_URL}/api/payments/moyasar/callback?order=${encodeURIComponent(orderNumber)}`;

  let response: Response;
  try {
    response = await fetch("https://api.moyasar.com/v1/invoices", {
      method: "POST",
      headers: {
        Authorization: `Basic ${Buffer.from(`${key}:`).toString("base64")}`,
        "Content-Type": "application/json",
      },
      body: JSON.stringify({
        amount: order.total,
        currency: "SAR",
        description: `طلب راحتك ${orderNumber}`,
        callback_url: callbackUrl,
      }),
      cache: "no-store",
    });
  } catch {
    return { ok: false, message: "تعذر الاتصال ببوابة الدفع، حاول مرة أخرى" };
  }

  const data = (await response.json().catch(() => ({}))) as { url?: string; message?: string };
  if (!response.ok || !data.url) {
    return { ok: false, message: data.message ? `تعذر بدء الدفع: ${data.message}` : `تعذر بدء الدفع (${response.status})` };
  }

  return { ok: true, url: data.url };
}
