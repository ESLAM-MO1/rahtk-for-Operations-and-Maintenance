import { NextResponse } from "next/server";
import { db } from "@/lib/db";
import { bearerToken, verifyPublicToken } from "@/lib/public-auth";

export const dynamic = "force-dynamic";

const headers = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Methods": "GET, OPTIONS",
  "Access-Control-Allow-Headers": "Content-Type, Authorization",
};

export async function OPTIONS() {
  return new NextResponse(null, { status: 204, headers });
}

export async function GET(request: Request) {
  const userId = verifyPublicToken(bearerToken(request));
  if (!userId) {
    return NextResponse.json(
      { ok: false, message: "جلسة غير صالحة" },
      { status: 401, headers },
    );
  }

  const user = await db.user.findUnique({
    where: { id: userId },
    select: {
      id: true,
      name: true,
      email: true,
      phone: true,
      role: true,
      avatarUrl: true,
      company: { select: { name: true, status: true, type: true } },
    },
  });
  if (!user) {
    return NextResponse.json(
      { ok: false, message: "المستخدم غير موجود" },
      { status: 404, headers },
    );
  }

  const [orders, quotes, notifications, points, subscriptions] = await Promise.all([
    db.order.findMany({
      where: { userId },
      orderBy: { createdAt: "desc" },
      take: 30,
      select: {
        id: true,
        number: true,
        status: true,
        total: true,
        createdAt: true,
        items: { select: { nameAr: true, qty: true, lineTotal: true } },
      },
    }),
    db.quote.findMany({
      where: { userId },
      orderBy: { createdAt: "desc" },
      take: 30,
      select: {
        id: true,
        number: true,
        status: true,
        contactName: true,
        note: true,
        createdAt: true,
        contract: { select: { number: true, status: true } },
      },
    }),
    db.notification.findMany({
      where: { userId },
      orderBy: { createdAt: "desc" },
      take: 20,
      select: { id: true, title: true, body: true, read: true, createdAt: true },
    }),
    db.pointEntry.aggregate({ where: { userId }, _sum: { delta: true } }),
    db.subscription.findMany({
      where: { userId },
      orderBy: { createdAt: "desc" },
      take: 20,
      select: { id: true, status: true, interval: true, nextRunAt: true, price: true },
    }),
  ]);

  return NextResponse.json(
    {
      ok: true,
      user,
      points: points._sum.delta ?? 0,
      orders,
      quotes,
      notifications,
      subscriptions,
    },
    { headers },
  );
}

export async function PATCH(request: Request) {
  const userId = verifyPublicToken(bearerToken(request));
  if (!userId) {
    return NextResponse.json(
      { ok: false, message: "جلسة غير صالحة" },
      { status: 401, headers },
    );
  }

  const body = (await request.json().catch(() => null)) as {
    avatarUrl?: unknown;
  } | null;
  const avatarUrl = typeof body?.avatarUrl === "string" ? body.avatarUrl : "";
  if (!/^data:image\/(png|jpeg|webp);base64,[A-Za-z0-9+/=]+$/.test(avatarUrl)) {
    return NextResponse.json(
      { ok: false, message: "صورة غير صالحة" },
      { status: 400, headers },
    );
  }
  if (avatarUrl.length > 2_000_000) {
    return NextResponse.json(
      { ok: false, message: "الصورة كبيرة جداً" },
      { status: 413, headers },
    );
  }

  await db.user.update({ where: { id: userId }, data: { avatarUrl } });
  return NextResponse.json({ ok: true, avatarUrl }, { headers });
}
