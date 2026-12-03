import { NextRequest, NextResponse } from "next/server";
import { db } from "@/lib/db";
import { env } from "@/lib/env";
import { notifyPaymentReceived } from "@/lib/mail";

export const dynamic = "force-dynamic";

export async function GET(request: NextRequest) {
  const invoiceId = request.nextUrl.searchParams.get("id");
  const orderNumber = request.nextUrl.searchParams.get("order");
  const key = env.PAYMENT_MOYASAR_SECRET_KEY;

  const finish = (status: "success" | "failed") => {
    const url = new URL("/checkout", env.APP_URL);
    url.searchParams.set("payment", status);
    if (orderNumber) url.searchParams.set("order", orderNumber);
    return NextResponse.redirect(url);
  };

  if (!invoiceId || !orderNumber || !key) return finish("failed");

  const order = await db.order.findUnique({
    where: { number: orderNumber },
    select: { id: true, total: true, userId: true, addressSnapshot: true },
  });
  if (!order) return finish("failed");

  let paid = false;
  try {
    const response = await fetch(`https://api.moyasar.com/v1/invoices/${encodeURIComponent(invoiceId)}`, {
      headers: { Authorization: `Basic ${Buffer.from(`${key}:`).toString("base64")}` },
      cache: "no-store",
    });
    if (response.ok) {
      const invoice = (await response.json()) as { status?: string; amount?: number; description?: string };
      paid =
        invoice.status === "paid" &&
        invoice.amount === order.total &&
        String(invoice.description ?? "").includes(orderNumber);
    }
  } catch {
    return finish("failed");
  }

  if (paid) {
    await db.order.update({
      where: { id: order.id },
      data: { paymentStatus: "paid", status: "confirmed" },
    });

    let recipient = "";
    if (order.userId) {
      const user = await db.user.findUnique({ where: { id: order.userId }, select: { email: true } });
      recipient = user?.email ?? "";
    }
    if (!recipient && order.addressSnapshot && typeof order.addressSnapshot === "object") {
      recipient = String((order.addressSnapshot as { email?: string }).email ?? "");
    }
    if (recipient) {
      await notifyPaymentReceived({ to: recipient, number: orderNumber, total: order.total });
    }
  }

  return finish(paid ? "success" : "failed");
}
