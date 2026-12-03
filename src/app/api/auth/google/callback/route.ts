import { NextRequest, NextResponse } from "next/server";
import { randomBytes } from "crypto";
import bcrypt from "bcryptjs";
import { db } from "@/lib/db";
import { env } from "@/lib/env";
import { createSession } from "@/lib/session";
import { notifyLogin } from "@/lib/mail";

export const dynamic = "force-dynamic";

export async function GET(request: NextRequest) {
  const fail = () => NextResponse.redirect(new URL("/account?error=google_failed", env.APP_URL));

  const code = request.nextUrl.searchParams.get("code");
  const state = request.nextUrl.searchParams.get("state");
  const savedState = request.cookies.get("rahtk_google_state")?.value;
  if (!code || !state || state !== savedState) return fail();

  const clientId = env.GOOGLE_CLIENT_ID;
  const clientSecret = env.GOOGLE_CLIENT_SECRET;
  if (!clientId || !clientSecret) return fail();

  const redirectUri = `${env.APP_URL}/api/auth/google/callback`;

  let tokenResponse: Response;
  try {
    tokenResponse = await fetch("https://oauth2.googleapis.com/token", {
      method: "POST",
      headers: { "Content-Type": "application/x-www-form-urlencoded" },
      body: new URLSearchParams({
        code,
        client_id: clientId,
        client_secret: clientSecret,
        redirect_uri: redirectUri,
        grant_type: "authorization_code",
      }),
      cache: "no-store",
    });
  } catch {
    return fail();
  }
  if (!tokenResponse.ok) return fail();

  const tokens = (await tokenResponse.json()) as { access_token?: string };
  if (!tokens.access_token) return fail();

  let infoResponse: Response;
  try {
    infoResponse = await fetch("https://www.googleapis.com/oauth2/v3/userinfo", {
      headers: { Authorization: `Bearer ${tokens.access_token}` },
      cache: "no-store",
    });
  } catch {
    return fail();
  }
  if (!infoResponse.ok) return fail();

  const info = (await infoResponse.json()) as {
    email?: string;
    email_verified?: boolean;
    name?: string;
    picture?: string;
  };
  const email = info.email?.trim().toLowerCase();
  if (!email || !info.email_verified) return fail();

  let user = await db.user.findUnique({ where: { email } });
  if (!user) {
    user = await db.user.create({
      data: {
        name: info.name || "مستخدم راحتك",
        email,
        passwordHash: await bcrypt.hash(randomBytes(24).toString("hex"), 10),
        avatarUrl: info.picture || null,
        role: "customer",
      },
    });
  }

  await notifyLogin({
    to: user.email,
    name: user.name,
    when: new Intl.DateTimeFormat("ar-SA", { dateStyle: "medium", timeStyle: "short" }).format(new Date()),
    method: "Google",
  });
  await createSession(user.id);

  const response = NextResponse.redirect(new URL(user.role === "admin" || user.role === "staff" ? "/admin" : "/account", env.APP_URL));
  response.cookies.delete("rahtk_google_state");
  return response;
}
