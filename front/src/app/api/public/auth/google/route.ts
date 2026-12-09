import { NextResponse } from "next/server";
import { randomBytes } from "crypto";
import bcrypt from "bcryptjs";
import { db } from "@/lib/db";
import { env } from "@/lib/env";
import { verifyGoogleIdToken } from "@/lib/google-auth";
import { signPublicToken } from "@/lib/public-auth";
import { notifyLogin } from "@/lib/mail";

export const dynamic = "force-dynamic";

const headers = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
  "Access-Control-Allow-Headers": "Content-Type",
};

export async function OPTIONS() {
  return new NextResponse(null, { status: 204, headers });
}

export async function POST(request: Request) {
  try {
    const body = (await request.json()) as { idToken?: unknown };
    const idToken =
      typeof body.idToken === "string" ? body.idToken.trim() : "";
    if (!idToken) {
      return NextResponse.json(
        { ok: false, message: "رمز الدخول غير صالح" },
        { status: 400, headers },
      );
    }

    const claims = await verifyGoogleIdToken(idToken, env.GOOGLE_CLIENT_ID ?? "");
    const email = claims?.email?.trim().toLowerCase();
    if (!claims || !email || !claims.email_verified) {
      return NextResponse.json(
        { ok: false, message: "تعذر التحقق من حساب Google" },
        { status: 401, headers },
      );
    }

    let user = await db.user.findUnique({ where: { email } });
    if (!user) {
      user = await db.user.create({
        data: {
          name: claims.name || "مستخدم راحتك",
          email,
          passwordHash: await bcrypt.hash(
            randomBytes(24).toString("hex"),
            10,
          ),
          avatarUrl: claims.picture || null,
          role: "customer",
        },
      });
    }

    if (user.role === "admin" || user.role === "staff") {
      return NextResponse.json(
        { ok: false, message: "هذا الحساب للوحة التحكم — سجّل دخولك من الموقع" },
        { status: 403, headers },
      );
    }

    await notifyLogin({
      to: user.email,
      name: user.name,
      when: new Intl.DateTimeFormat("ar-SA", {
        dateStyle: "medium",
        timeStyle: "short",
      }).format(new Date()),
      method: "Google",
    });

    return NextResponse.json(
      {
        ok: true,
        token: signPublicToken(user.id),
        user: {
          id: user.id,
          name: user.name,
          email: user.email,
          phone: user.phone,
          role: user.role,
        },
      },
      { headers },
    );
  } catch {
    return NextResponse.json(
      { ok: false, message: "تعذر تسجيل الدخول عبر Google" },
      { status: 500, headers },
    );
  }
}