import "server-only";
import { createHmac, timingSafeEqual } from "crypto";

const secret = process.env.AUTH_SECRET ?? "rahtk-public-token-secret";

export function signPublicToken(userId: string) {
  const expires = Date.now() + 1000 * 60 * 60 * 24 * 30;
  const payload = `${userId}.${expires}`;
  const signature = createHmac("sha256", secret).update(payload).digest("hex");
  return Buffer.from(`${payload}.${signature}`).toString("base64url");
}

export function verifyPublicToken(token: string | null | undefined) {
  if (!token) return null;
  try {
    const decoded = Buffer.from(token, "base64url").toString("utf8");
    const parts = decoded.split(".");
    if (parts.length !== 3) return null;
    const [userId, expires, signature] = parts;
    if (!userId || !expires || Number.isNaN(Number(expires))) return null;
    if (Date.now() > Number(expires)) return null;
    const expected = createHmac("sha256", secret)
      .update(`${userId}.${expires}`)
      .digest("hex");
    if (expected.length !== signature.length) return null;
    if (!timingSafeEqual(Buffer.from(expected), Buffer.from(signature))) return null;
    return userId;
  } catch {
    return null;
  }
}

export function bearerToken(request: Request) {
  const header = request.headers.get("authorization") ?? "";
  if (!header.toLowerCase().startsWith("bearer ")) return null;
  return header.slice(7).trim();
}
