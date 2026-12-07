import "server-only";
import nodemailer from "nodemailer";
import { env, site } from "@/lib/env";

function esc(value: string): string {
  return value.replace(/[&<>"']/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" })[c] ?? c);
}

export async function sendNewsletterEmail(input: { to: string; subject: string; body: string }): Promise<void> {
  const host = env.SMTP_HOST;
  const pass = env.SMTP_PASS;
  const user = env.SMTP_USER;
  if (!host || !pass || !user) throw new Error("SMTP غير مُعدّ على السيرفر");

  const transporter = nodemailer.createTransport({
    host,
    port: Number(env.SMTP_PORT ?? 465),
    secure: env.SMTP_SECURE !== "false" && env.SMTP_SECURE !== "0" && env.SMTP_SECURE !== "none",
    auth: { user, pass },
  });

  const paragraphs = input.body
    .split(/\n+/)
    .map((line) => line.trim())
    .filter(Boolean)
    .map((line) => `<p style="margin:0 0 14px;line-height:1.9;color:#42544c;font-size:14px;">${esc(line)}</p>`)
    .join("");

  const html = `
  <div dir="rtl" style="margin:0;padding:0;background:#f4f7f5;font-family:Tahoma,Arial,sans-serif;">
    <table role="presentation" width="100%" cellpadding="0" cellspacing="0" style="background:#f4f7f5;padding:28px 12px;">
      <tr><td align="center">
        <table role="presentation" width="100%" cellpadding="0" cellspacing="0" style="max-width:600px;background:#ffffff;border-radius:18px;overflow:hidden;box-shadow:0 6px 24px rgba(12,60,40,.08);">
          <tr><td style="background:#0d5138;padding:28px 32px;text-align:center;">
            <div style="color:#ffffff;font-size:26px;font-weight:800;">راحتك</div>
            <div style="color:#bfe3d0;font-size:12px;margin-top:6px;">للتشغيل والصيانة</div>
          </td></tr>
          <tr><td style="padding:32px 32px 8px;">
            <h1 style="margin:0 0 18px;font-size:21px;color:#123d2b;">${esc(input.subject)}</h1>
            ${paragraphs}
          </td></tr>
          <tr><td style="padding:20px 32px;text-align:center;">
            <a href="${esc(site.url)}" style="display:inline-block;background:#0d5138;color:#ffffff;text-decoration:none;padding:13px 28px;border-radius:10px;font-size:14px;font-weight:700;">زيارة موقع راحتك</a>
          </td></tr>
          <tr><td style="padding:24px 32px 30px;text-align:center;color:#8b9a92;font-size:11px;line-height:1.8;border-top:1px solid #eef2ef;">
            تصلك هذه الرسالة لأنك اشتركت في النشرة البريدية لشركة راحتك للتشغيل والصيانة.<br/>
            <a href="${esc(site.url)}" style="color:#0d5138;text-decoration:none;">${esc(site.url)}</a>
          </td></tr>
        </table>
      </td></tr>
    </table>
  </div>`;

  await transporter.sendMail({
    from: `"${env.SMTP_FROM_NAME ?? site.name}" <${env.SMTP_FROM ?? user}>`,
    to: input.to,
    subject: input.subject,
    html,
  });
}
