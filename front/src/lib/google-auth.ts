import "server-only";
import { createPublicKey, verify } from "crypto";

type Jwk = {
  kty: string;
  use?: string;
  kid?: string;
  n: string;
  e: string;
  alg: string;
};

type GoogleClaims = {
  iss?: string;
  aud?: string | string[];
  exp?: number;
  email?: string;
  email_verified?: boolean;
  name?: string;
  picture?: string;
};

let certCache: { keys: Jwk[]; at: number } | null = null;

async function googleCertificates(): Promise<Jwk[]> {
  if (certCache && Date.now() - certCache.at < 60_000) {
    return certCache.keys;
  }
  const response = await fetch("https://www.googleapis.com/oauth2/v3/certs", {
    cache: "no-store",
  });
  if (!response.ok) {
    throw new Error("Google certs unavailable");
  }
  const body = (await response.json()) as { keys?: Jwk[] };
  certCache = { keys: body.keys ?? [], at: Date.now() };
  return certCache.keys;
}

export async function verifyGoogleIdToken(
  idToken: string,
  expectedAud: string,
): Promise<GoogleClaims | null> {
  const parts = idToken.split(".");
  if (parts.length !== 3) return null;

  let header: { kid?: string; alg?: string };
  let claims: GoogleClaims;
  try {
    header = JSON.parse(Buffer.from(parts[0], "base64url").toString("utf8"));
    claims = JSON.parse(Buffer.from(parts[1], "base64url").toString("utf8"));
  } catch {
    return null;
  }

  if (header.alg !== "RS256") return null;
  if (claims.iss !== "accounts.google.com" && claims.iss !== "https://accounts.google.com") {
    return null;
  }
  if (expectedAud) {
    const audiences = Array.isArray(claims.aud) ? claims.aud : [claims.aud];
    if (!audiences.includes(expectedAud)) return null;
  }
  if (!claims.exp || claims.exp * 1000 < Date.now()) return null;

  try {
    const certs = await googleCertificates();
    const jwk = certs.find((key) => key.kid === header.kid);
    if (!jwk) return null;
    const key = createPublicKey({
      key: { kty: jwk.kty, n: jwk.n, e: jwk.e },
      format: "jwk",
    });
    const signed = Buffer.from(`${parts[0]}.${parts[1]}`);
    const signature = Buffer.from(parts[2], "base64url");
    if (!verify(null, signed, key, signature)) return null;
    return claims;
  } catch {
    return null;
  }
}