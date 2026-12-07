import "server-only";
import { env } from "@/lib/env";

export type SmsInput = {
  to: string;
  message: string;
};

/**
 * Generic SMS gateway adapter.
 * Configure SMS_API_URL, SMS_API_KEY and SMS_SENDER in the server environment.
 * The gateway receives a JSON POST with { to, message, sender } and a Bearer key.
 */
export async function sendSms(input: SmsInput): Promise<void> {
  if (!env.SMS_API_URL || !env.SMS_API_KEY) {
    throw new Error("بوابة الرسائل النصية غير مُعدّة على السيرفر (SMS_API_URL / SMS_API_KEY)");
  }

  const response = await fetch(env.SMS_API_URL, {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
      Authorization: `Bearer ${env.SMS_API_KEY}`,
    },
    body: JSON.stringify({
      to: input.to,
      message: input.message,
      sender: env.SMS_SENDER ?? "RAHTK",
    }),
  });

  if (!response.ok) {
    const detail = await response.text().catch(() => "");
    throw new Error(`فشل إرسال SMS (${response.status})${detail ? ` — ${detail.slice(0, 160)}` : ""}`);
  }
}
