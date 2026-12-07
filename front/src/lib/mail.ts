import "server-only";
import nodemailer from "nodemailer";
import { env, site } from "@/lib/env";
import { formatSar } from "@/lib/money";

export type MailInput = {
  to: string;
  subject: string;
  title: string;
  greeting: string;
  paragraphs: string[];
  details?: { label: string; value: string }[];
  cta?: { label: string; href: string };
};

/** Generic branded mail for the modules that build their own copy. */
export async function sendTemplatedMail(input: MailInput): Promise<void> {
  await sendMail(input).catch(() => undefined);
}

function esc(value: string): string {
  return value.replace(/[&<>"']/g, (char) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" })[char] ?? char);
}

function template({ title, greeting, paragraphs, details, cta }: Omit<MailInput, "to" | "subject">): string {
  const rows = (details ?? [])
    .map(
      (row) => `
        <tr>
          <td style="padding:10px 14px;border-bottom:1px solid #e8eeea;text-align:right;color:#5f6f68;font-size:13px;">${esc(row.label)}</td>
          <td style="padding:10px 14px;border-bottom:1px solid #e8eeea;text-align:left;color:#123d2b;font-size:13px;font-weight:700;">${esc(row.value)}</td>
        </tr>`,
    )
    .join("");

  const body = paragraphs.map((text) => `<p style="margin:0 0 12px;line-height:1.9;color:#42544c;font-size:14px;">${esc(text)}</p>`).join("");

  return `
  <div dir="rtl" style="margin:0;padding:0;background:#f4f7f5;font-family:Tahoma,Arial,sans-serif;">
    <table role="presentation" width="100%" cellpadding="0" cellspacing="0" style="background:#f4f7f5;padding:28px 12px;">
      <tr><td align="center">
        <table role="presentation" width="100%" cellpadding="0" cellspacing="0" style="max-width:600px;background:#ffffff;border-radius:18px;overflow:hidden;box-shadow:0 6px 24px rgba(12,60,40,.08);">
          <tr><td style="background:#0d5138;padding:28px 32px;text-align:center;">
            <div style="color:#ffffff;font-size:26px;font-weight:800;letter-spacing:.5px;">راحتك</div>
            <div style="color:#bfe3d0;font-size:12px;margin-top:6px;">للتشغيل والصيانة</div>
          </td></tr>
          <tr><td style="padding:32px 32px 8px;">
            <h1 style="margin:0 0 16px;font-size:21px;color:#123d2b;">${esc(title)}</h1>
            <p style="margin:0 0 18px;font-size:14px;color:#123d2b;font-weight:700;">${esc(greeting)}</p>
            ${body}
          </td></tr>
          ${rows ? `<tr><td style="padding:12px 32px 8px;"><table role="presentation" width="100%" cellpadding="0" cellspacing="0" style="border:1px solid #e8eeea;border-radius:12px;overflow:hidden;">${rows}</table></td></tr>` : ""}
          ${
            cta
              ? `<tr><td style="padding:20px 32px;text-align:center;"><a href="${esc(cta.href)}" style="display:inline-block;background:#0d5138;color:#ffffff;text-decoration:none;padding:13px 28px;border-radius:10px;font-size:14px;font-weight:700;">${esc(cta.label)}</a></td></tr>`
              : ""
          }
          <tr><td style="padding:24px 32px 30px;text-align:center;color:#8b9a92;font-size:11px;line-height:1.8;border-top:1px solid #eef2ef;">
            هذه الرسالة أُرسلت من ${esc(site.name)} — لا ترد عليها مباشرة.<br/>
            <a href="${esc(site.url)}" style="color:#0d5138;text-decoration:none;">${esc(site.url)}</a>
          </td></tr>
        </table>
      </td></tr>
    </table>
  </div>`;
}

async function sendMail(input: MailInput): Promise<void> {
  const host = env.SMTP_HOST;
  const pass = env.SMTP_PASS;
  const user = env.SMTP_USER;
  if (!host || !pass || !user) return;

  const transporter = nodemailer.createTransport({
    host,
    port: Number(env.SMTP_PORT ?? 465),
    secure: env.SMTP_SECURE !== "false" && env.SMTP_SECURE !== "0" && env.SMTP_SECURE !== "none",
    auth: { user, pass },
  });

  await transporter.sendMail({
    from: `"${env.SMTP_FROM_NAME ?? site.name}" <${env.SMTP_FROM ?? user}>`,
    to: input.to,
    subject: input.subject,
    html: template(input),
  });
}

export async function notifyOrderCreated(input: {
  to: string;
  number: string;
  total: number;
  paymentMethodLabel: string;
  isOnline: boolean;
}) {
  await sendMail({
    to: input.to,
    subject: `تأكيد طلبك ${input.number} — راحتك`,
    title: "استلمنا طلبك",
    greeting: "أهلاً بك في راحتك",
    paragraphs: [
      "شكراً لثقتك بنا. تم تسجيل طلبك بنجاح وسنتواصل معك لتأكيد التوصيل في أقرب وقت.",
      input.isOnline
        ? "سيتم تحويلك لإتمام الدفع الآمن. بعد تأكيد الدفع ستصلك رسالة أخرى بالتفاصيل."
        : "يمكنك الدفع عند الاستلام أو تحويل بنكي حسب اختيارك.",
    ],
    details: [
      { label: "رقم الطلب", value: input.number },
      { label: "الإجمالي", value: formatSar(input.total) },
      { label: "طريقة الدفع", value: input.paymentMethodLabel },
    ],
    cta: { label: "تابع طلباتك", href: `${site.url}/account` },
  }).catch(() => undefined);
}

export async function notifyPaymentReceived(input: { to: string; number: string; total: number }) {
  await sendMail({
    to: input.to,
    subject: `تم تأكيد دفع طلبك ${input.number} — راحتك`,
    title: "تم تأكيد الدفع",
    greeting: " يسعدنا إبلاغك",
    paragraphs: ["تم استلام دفعتك بنجاح، وسنبدأ تجهيز طلبك فوراً.", "احتفظ بهذه الرسالة كإثبات للدفع."],
    details: [
      { label: "رقم الطلب", value: input.number },
      { label: "المبلغ المدفوع", value: formatSar(input.total) },
      { label: "الحالة", value: "مدفوع — قيد التجهيز" },
    ],
    cta: { label: "عرض طلباتك", href: `${site.url}/account` },
  }).catch(() => undefined);
}

export async function notifyLogin(input: { to: string; name: string; when: string; method: string }) {
  await sendMail({
    to: input.to,
    subject: "دخول جديد إلى حسابك في راحتك",
    title: "تم تسجيل دخول إلى حسابك",
    greeting: `أهلاً ${input.name}`,
    paragraphs: [
      "سجّلنا دخولاً جديداً إلى حسابك في راحتك. إذا كنت أنت فلا يلزمك فعل أي شيء.",
      "إذا لم تكن أنت، غيّر كلمة المرور فوراً من صفحة الحساب.",
    ],
    details: [
      { label: "الوقت", value: input.when },
      { label: "طريقة الدخول", value: input.method },
    ],
    cta: { label: "راجع حسابك", href: `${site.url}/account` },
  }).catch(() => undefined);
}

export async function notifyPasswordReset(input: { to: string; name: string; link: string }) {
  await sendMail({
    to: input.to,
    subject: "إعادة تعيين كلمة المرور — راحتك",
    title: "إعادة تعيين كلمة المرور",
    greeting: `أهلاً ${input.name}`,
    paragraphs: [
      "استلمنا طلباً لإعادة تعيين كلمة المرور الخاصة بحسابك.",
      "اضغط الزر أدناه لاختيار كلمة مرور جديدة. الرابط صالح لمدة ساعة واحدة فقط.",
      "إذا لم تكن أنت من طلب ذلك، تجاهل هذه الرسالة ولن يتغير حسابك.",
    ],
    cta: { label: "اختيار كلمة مرور جديدة", href: input.link },
  }).catch(() => undefined);
}

export async function notifyReviewReceived(input: { to: string; name: string }) {
  await sendMail({
    to: input.to,
    subject: "شكراً لمشاركتنا رأيك — راحتك",
    title: "وصلنا رأيك",
    greeting: `أهلاً ${input.name}`,
    paragraphs: ["شكراً لك على وقتك. رأيك ظاهر الآن في صفحة آراء عملائنا ويساعد غيرك على اختيار الأفضل."],
    cta: { label: "شاهد الآراء", href: `${site.url}/#add-review` },
  }).catch(() => undefined);
}

/** Quote accepted by the sales team — the customer gets the thread + contract. */
export async function notifyQuoteAccepted(input: { to: string; name: string; number: string }) {
  await sendMail({
    to: input.to,
    subject: `تم قبول عرض السعر ${input.number} — راحتك`,
    title: "تم قبول عرض السعر",
    greeting: `أهلاً ${input.name}`,
    paragraphs: [
      "سعدنا بتواصلك معنا، وتم قبول عرض السعر الخاص بك.",
      "افتح حسابك لمتابعة المحادثة مع فريق المبيعات ومراجعة نموذج عقد الاتفاقية قبل التوقيع.",
    ],
    details: [{ label: "رقم عرض السعر", value: input.number }],
    cta: { label: "فتح المحادثة والعقد", href: `${site.url}/account` },
  }).catch(() => undefined);
}

/** Contract agreement notice — body carries the full contract text as a pre block. */
export async function sendContractEmail(input: {
  to: string;
  clientName: string;
  contractNumber: string;
  text: string;
}) {
  const body = input.text
    .split("\n")
    .map((line) => esc(line))
    .join("<br/>");

  const html = `
  <div dir="rtl" style="margin:0;padding:0;background:#f4f7f5;font-family:Tahoma,Arial,sans-serif;">
    <table role="presentation" width="100%" cellpadding="0" cellspacing="0" style="background:#f4f7f5;padding:28px 12px;">
      <tr><td align="center">
        <table role="presentation" width="100%" cellpadding="0" cellspacing="0" style="max-width:680px;background:#ffffff;border-radius:18px;overflow:hidden;box-shadow:0 6px 24px rgba(12,60,40,.08);">
          <tr><td style="background:#0d5138;padding:28px 32px;text-align:center;">
            <div style="color:#ffffff;font-size:26px;font-weight:800;letter-spacing:.5px;">راحتك</div>
            <div style="color:#bfe3d0;font-size:12px;margin-top:6px;">للتشغيل والصيانة</div>
          </td></tr>
          <tr><td style="padding:32px 32px 8px;">
            <h1 style="margin:0 0 12px;font-size:21px;color:#123d2b;">عقد الاتفاقية جاهز للمراجعة</h1>
            <p style="margin:0 0 16px;font-size:14px;color:#123d2b;font-weight:700;">أهلاً ${esc(input.clientName)}</p>
            <p style="margin:0 0 12px;line-height:1.9;color:#42544c;font-size:14px;">أرسلنا لك عقد الاتفاقية رقم ${esc(input.contractNumber)}. راجع البنود، وعند موافقتك وقّع إلكترونياً من صفحة عرض السعر في حسابك.</p>
          </td></tr>
          <tr><td style="padding:16px 32px;">
            <div style="border:1px solid #e8eeea;border-radius:12px;padding:20px 22px;background:#fbfdfc;font-size:13px;line-height:2;color:#42544c;">
              ${body}
            </div>
          </td></tr>
          <tr><td style="padding:20px 32px;text-align:center;">
            <a href="${esc(site.url)}/account" style="display:inline-block;background:#0d5138;color:#ffffff;text-decoration:none;padding:13px 28px;border-radius:10px;font-size:14px;font-weight:700;">فتح حسابي والمراجعة</a>
          </td></tr>
          <tr><td style="padding:24px 32px 30px;text-align:center;color:#8b9a92;font-size:11px;line-height:1.8;border-top:1px solid #eef2ef;">
            هذه الرسالة أُرسلت من ${esc(site.name)} — لا ترد عليها مباشرة.<br/>
            <a href="${esc(site.url)}" style="color:#0d5138;text-decoration:none;">${esc(site.url)}</a>
          </td></tr>
        </table>
      </td></tr>
    </table>
  </div>`;

  const host = env.SMTP_HOST;
  const pass = env.SMTP_PASS;
  const user = env.SMTP_USER;
  if (!host || !pass || !user) return;

  const transporter = nodemailer.createTransport({
    host,
    port: Number(env.SMTP_PORT ?? 465),
    secure: env.SMTP_SECURE !== "false" && env.SMTP_SECURE !== "0" && env.SMTP_SECURE !== "none",
    auth: { user, pass },
  });

  await transporter.sendMail({
    from: `"${env.SMTP_FROM_NAME ?? site.name}" <${env.SMTP_FROM ?? user}>`,
    to: input.to,
    subject: `عقد الاتفاقية ${input.contractNumber} — ${input.clientName}`,
    html,
  }).catch(() => undefined);
}

/** Referral received — copy goes to the company inbox. */
export async function notifyReferralReceived(input: {
  to: string;
  number: string;
  referrerName: string;
  clients: {
    name: string;
    phone: string;
    area: string;
    district: string;
    address?: string;
    housingType: string;
    services: string[];
  }[];
}) {
  const rows = input.clients
    .map(
      (client) => `
        <tr>
          <td style="padding:8px 14px;border-bottom:1px solid #e8eeea;color:#123d2b;font-size:13px;font-weight:700;">${esc(client.name)}</td>
          <td style="padding:8px 14px;border-bottom:1px solid #e8eeea;color:#42544c;font-size:13px;" dir="ltr">${esc(client.phone)}</td>
          <td style="padding:8px 14px;border-bottom:1px solid #e8eeea;color:#42544c;font-size:13px;">${esc(client.address && client.address !== "—" ? client.address : `${client.area} — ${client.district}`)}</td>
          <td style="padding:8px 14px;border-bottom:1px solid #e8eeea;color:#42544c;font-size:13px;">${esc(client.housingType)}</td>
        </tr>`,
    )
    .join("");

  await sendMail({
    to: input.to,
    subject: `ترشيح عميل جديد ${input.number} — راحتك`,
    title: "وصلنا ترشيح عميل",
    greeting: "ترشيح جديد من عميل قائم",
    paragraphs: [
      `قام ${input.referrerName} بترشيح ${input.clients.length} عميل. يرجى التواصل معهم لعرض خدماتنا.`,
    ],
    details: [
      { label: "رقم الترشيح", value: input.number },
      { label: "اسم المرشح", value: input.referrerName },
      { label: "عدد العملاء", value: String(input.clients.length) },
    ],
    cta: { label: "عرض الترشيحات", href: `${site.url}/admin/referrals` },
  }).catch(() => undefined);

  // Include the client table in a second mail so the sales team has the details inline.
  const host = env.SMTP_HOST;
  const pass = env.SMTP_PASS;
  const user = env.SMTP_USER;
  if (!host || !pass || !user) return;

  const transporter = nodemailer.createTransport({
    host,
    port: Number(env.SMTP_PORT ?? 465),
    secure: env.SMTP_SECURE !== "false" && env.SMTP_SECURE !== "0" && env.SMTP_SECURE !== "none",
    auth: { user, pass },
  });

  const html = `
  <div dir="rtl" style="margin:0;padding:0;background:#f4f7f5;font-family:Tahoma,Arial,sans-serif;">
    <table role="presentation" width="100%" cellpadding="0" cellspacing="0" style="background:#f4f7f5;padding:28px 12px;">
      <tr><td align="center">
        <table role="presentation" width="100%" cellpadding="0" cellspacing="0" style="max-width:680px;background:#ffffff;border-radius:18px;overflow:hidden;box-shadow:0 6px 24px rgba(12,60,40,.08);">
          <tr><td style="background:#0d5138;padding:24px 32px;text-align:center;">
            <div style="color:#ffffff;font-size:22px;font-weight:800;">راحتك</div>
            <div style="color:#bfe3d0;font-size:12px;margin-top:4px;">تفاصيل الترشيح ${esc(input.number)}</div>
          </td></tr>
          <tr><td style="padding:24px 32px;">
            <p style="margin:0 0 16px;font-size:14px;color:#42544c;">العملاء المرشَّحون من ${esc(input.referrerName)}:</p>
            <table role="presentation" width="100%" cellpadding="0" cellspacing="0" style="border:1px solid #e8eeea;border-radius:12px;overflow:hidden;">
              <tr>
                <th style="padding:10px 14px;background:#f2f7f4;color:#123d2b;font-size:12px;text-align:right;">العميل</th>
                <th style="padding:10px 14px;background:#f2f7f4;color:#123d2b;font-size:12px;text-align:right;">الجوال</th>
                <th style="padding:10px 14px;background:#f2f7f4;color:#123d2b;font-size:12px;text-align:right;">العنوان الوطني</th>
                <th style="padding:10px 14px;background:#f2f7f4;color:#123d2b;font-size:12px;text-align:right;">نوع السكن</th>
              </tr>
              ${rows}
            </table>
          </td></tr>
          <tr><td style="padding:8px 32px 28px;text-align:center;color:#8b9a92;font-size:11px;border-top:1px solid #eef2ef;">
            <a href="${esc(site.url)}/admin/referrals" style="color:#0d5138;text-decoration:none;">فتح لوحة الترشيحات</a>
          </td></tr>
        </table>
      </td></tr>
    </table>
  </div>`;

  await transporter.sendMail({
    from: `"${env.SMTP_FROM_NAME ?? site.name}" <${env.SMTP_FROM ?? user}>`,
    to: input.to,
    subject: `تفاصيل عملاء الترشيح ${input.number}`,
    html,
  }).catch(() => undefined);
}
