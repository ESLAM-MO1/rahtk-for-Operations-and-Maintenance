import { NextResponse } from "next/server";
import { db } from "@/lib/db";
import { bearerToken, verifyPublicToken } from "@/lib/public-auth";
import { reference } from "@/lib/reference";

export const dynamic = "force-dynamic";

const headers = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Methods": "GET, POST, OPTIONS",
  "Access-Control-Allow-Headers": "Content-Type, Authorization",
};

async function threadFor(userId: string) {
  const existing = await db.quote.findFirst({
    where: { userId },
    orderBy: { createdAt: "desc" },
    select: { id: true },
  });
  if (existing) return existing.id;

  const user = await db.user.findUnique({
    where: { id: userId },
    select: { name: true, phone: true, email: true },
  });
  const quote = await db.quote.create({
    data: {
      number: reference("QT"),
      contactName: user?.name ?? "عميل راحتك",
      phone: user?.phone ?? "",
      email: user?.email ?? null,
      placeType: "company",
      note: "محادثة من التطبيق",
      status: "requested",
      userId,
    },
  });
  return quote.id;
}

export async function OPTIONS() {
  return new NextResponse(null, { status: 204, headers });
}

export async function GET(request: Request) {
  const userId = verifyPublicToken(bearerToken(request));
  if (!userId) {
    return NextResponse.json(
      { ok: false, message: "سجل الدخول أولاً" },
      { status: 401, headers },
    );
  }
  const quote = await db.quote.findFirst({
    where: { userId },
    orderBy: { createdAt: "desc" },
    select: { id: true },
  });
  const messages = quote
    ? await db.chatMessage.findMany({
        where: { quoteId: quote.id },
        orderBy: { createdAt: "asc" },
        take: 100,
        select: { id: true, body: true, authorRole: true, createdAt: true },
      })
    : [];
  return NextResponse.json({ ok: true, messages }, { headers });
}

export async function POST(request: Request) {
  const userId = verifyPublicToken(bearerToken(request));
  if (!userId) {
    return NextResponse.json(
      { ok: false, message: "سجل الدخول أولاً" },
      { status: 401, headers },
    );
  }
  try {
    const body = (await request.json()) as Record<string, unknown>;
    const text = String(body.body ?? "").trim();
    if (text.length === 0 || text.length > 4000) {
      return NextResponse.json(
        { ok: false, message: "اكتب رسالة أولاً" },
        { status: 400, headers },
      );
    }
    const quoteId = await threadFor(userId);
    const message = await db.chatMessage.create({
      data: {
        quoteId,
        userId,
        authorId: userId,
        authorRole: "customer",
        body: text,
      },
    });
    return NextResponse.json(
      {
        ok: true,
        id: message.id,
        body: message.body,
        authorRole: message.authorRole,
      },
      { headers },
    );
  } catch {
    return NextResponse.json(
      { ok: false, message: "تعذر إرسال الرسالة" },
      { status: 500, headers },
    );
  }
}
