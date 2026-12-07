"use server";

import { z } from "zod";
import { db } from "@/lib/db";
import { requireAdmin } from "@/lib/session";
import { sendTemplatedMail } from "@/lib/mail";
import { sendSms } from "@/lib/sms";

export type MessageState = { ok: boolean; message?: string; sent?: number; failed?: number };

const schema = z.object({
  audience: z.enum(["all", "one"]),
  customerId: z.string().optional(),
  channel: z.enum(["email", "sms"]),
  subject: z.string().trim().min(3, "اكتب عنوان الرسالة").max(150),
  body: z.string().trim().min(10, "اكتب محتوى الرسالة (10 أحرف على الأقل)").max(4000),
});

export async function sendCustomerMessageAction(
  _state: MessageState,
  formData: FormData,
): Promise<MessageState> {
  await requireAdmin();

  const parsed = schema.safeParse({
    audience: formData.get("audience") ?? "all",
    customerId: formData.get("customerId") ?? "",
    channel: formData.get("channel") ?? "email",
    subject: formData.get("subject") ?? "",
    body: formData.get("body") ?? "",
  });
  if (!parsed.success) {
    return { ok: false, message: parsed.error.issues[0]?.message ?? "تحقق من البيانات" };
  }

  const { audience, channel, subject, body } = parsed.data;
  const users = await db.user.findMany({
    where:
      audience === "one"
        ? { id: parsed.data.customerId || "__none__", role: "customer" }
        : { role: "customer" },
    select: { id: true, name: true, email: true, phone: true },
  });

  if (users.length === 0) {
    return { ok: false, message: "لا يوجد عملاء مطابقون لإرسال الرسالة إليهم" };
  }

  let sent = 0;
  let failed = 0;
  let lastError = "";

  for (const user of users) {
    try {
      if (channel === "email") {
        await sendTemplatedMail({
          to: user.email,
          subject,
          title: subject,
          greeting: `أهلاً ${user.name}`,
          paragraphs: body.split(/\n+/).map((line) => line.trim()).filter(Boolean),
        });
      } else {
        if (!user.phone) throw new Error("لا يوجد رقم جوال مسجّل لهذا العميل");
        await sendSms({ to: user.phone, message: `${subject}\n${body}` });
      }
      sent += 1;
    } catch (error) {
      failed += 1;
      lastError = error instanceof Error ? error.message : String(error);
    }
  }

  return {
    ok: failed === 0,
    sent,
    failed,
    message:
      failed === 0
        ? `تم إرسال الرسالة إلى ${sent} عميل بنجاح`
        : `تم الإرسال إلى ${sent} وفشل الإرسال إلى ${failed}${lastError ? ` — السبب: ${lastError}` : ""}`,
  };
}
