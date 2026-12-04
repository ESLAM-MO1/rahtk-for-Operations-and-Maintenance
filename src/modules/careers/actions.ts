"use server";

import { revalidatePath } from "next/cache";
import { redirect } from "next/navigation";
import { z } from "zod";
import { db } from "@/lib/db";
import { env, site } from "@/lib/env";
import { reference } from "@/lib/reference";
import { getSessionUser, requireAdmin } from "@/lib/session";
import { normalizePhone } from "@/lib/phone";
import { sendTemplatedMail } from "@/lib/mail";
import { notifyAdmins } from "@/modules/notifications/create";
import {
  nationalAddressSchema,
  formatNationalAddress,
  readNationalAddress,
} from "@/lib/national-address";
import {
  CAREER_STATUSES,
  JOB_EMPLOYMENT_TYPES,
  type CareerStatus,
} from "@/lib/careers-training";

export type ApplicationState = { ok: boolean; message?: string; number?: string };

const MAX_CV_BYTES = 5 * 1024 * 1024;
const ALLOWED_EXT = ["pdf", "doc", "docx"] as const;
const ALLOWED_MIME = [
  "application/pdf",
  "application/msword",
  "application/vnd.openxmlformats-officedocument.wordprocessingml.document",
];

const applicationSchema = z.object({
  jobId: z.string().min(1, "اختر الوظيفة"),
  fullName: z.string().trim().min(3, "اكتب الاسم كاملاً"),
  email: z.string().trim().toLowerCase().email("أدخل بريداً إلكترونياً صحيحاً"),
  phone: z.string().trim().regex(/^(?:05\d{8}|\+\d{7,15})$/, "أدخل رقم جوال صحيح"),
  nationalId: z.string().trim().optional().or(z.literal("")),
  address: nationalAddressSchema,
  experienceYears: z.string().trim().optional().or(z.literal("")),
  expectedSalary: z.string().trim().optional().or(z.literal("")),
  availableFrom: z.string().trim().optional().or(z.literal("")),
  notes: z.string().trim().max(2000).optional().or(z.literal("")),
});

function isUpload(value: FormDataEntryValue | null): value is File {
  return !!value && typeof value !== "string" && typeof value.arrayBuffer === "function" && value.size > 0;
}

function cvError(file: File): string | null {
  const name = file.name.toLowerCase();
  const ext = name.includes(".") ? name.split(".").pop() ?? "" : "";
  if (!(ALLOWED_EXT as readonly string[]).includes(ext)) return "المرفقات المقبولة: PDF أو DOC أو DOCX";
  if (file.size > MAX_CV_BYTES) return "حجم السيرة الذاتية لا يتجاوز 5 ميجابايت";
  if (file.type && !ALLOWED_MIME.includes(file.type)) return "صيغة السيرة الذاتية غير مدعومة";
  return null;
}

/** Public: submit a CV against an active job. */
export async function submitCareerApplication(
  _state: ApplicationState,
  formData: FormData,
): Promise<ApplicationState> {
  const cv = formData.get("cv");
  if (!isUpload(cv)) return { ok: false, message: "أرفق سيرتك الذاتية بصيغة PDF أو Word" };

  const invalidCv = cvError(cv);
  if (invalidCv) return { ok: false, message: invalidCv };

  const parsed = applicationSchema.safeParse({
    jobId: formData.get("jobId") ?? "",
    fullName: formData.get("fullName") ?? "",
    email: formData.get("email") ?? "",
    phone: normalizePhone(formData.get("phone"), formData.get("phone-local")),
    nationalId: formData.get("nationalId") ?? "",
    address: readNationalAddress(formData),
    experienceYears: formData.get("experienceYears") ?? "",
    expectedSalary: formData.get("expectedSalary") ?? "",
    availableFrom: formData.get("availableFrom") ?? "",
    notes: formData.get("notes") ?? "",
  });

  if (!parsed.success) {
    return { ok: false, message: parsed.error.issues[0]?.message ?? "تحقق من البيانات" };
  }

  const job = await db.job.findUnique({ where: { id: parsed.data.jobId }, select: { id: true, title: true, isActive: true } });
  if (!job || !job.isActive) return { ok: false, message: "هذه الوظيفة غير متاحة حالياً" };

  const bytes = new Uint8Array(await cv.arrayBuffer());
  const head = Buffer.from(bytes.subarray(0, 4));
  const signatureOk =
    head.subarray(0, 4).toString("latin1") === "%PDF" ||
    head.subarray(0, 2).toString("latin1") === "PK" ||
    head.equals(Buffer.from([0xd0, 0xcf, 0x11, 0xe0]));
  if (!signatureOk) return { ok: false, message: "ملف السيرة الذاتية غير صالح" };

  const number = reference("APP");
  const addr = parsed.data.address;
  const user = await getSessionUser();

  const application = await db.careerApplication.create({
    data: {
      number,
      jobId: job.id,
      userId: user?.id ?? null,
      fullName: parsed.data.fullName,
      email: parsed.data.email,
      phone: parsed.data.phone,
      nationalId: parsed.data.nationalId || null,
      city: addr.city,
      district: addr.district,
      street: addr.street,
      buildingNumber: addr.buildingNumber,
      postalCode: addr.postalCode,
      additionalNumber: addr.additionalNumber || null,
      shortAddress: addr.shortAddress,
      experienceYears: parsed.data.experienceYears || null,
      expectedSalary: parsed.data.expectedSalary || null,
      availableFrom: parsed.data.availableFrom || null,
      notes: parsed.data.notes || null,
      cvBytes: bytes,
      cvName: cv.name.slice(0, 200),
      cvMime: cv.type || "application/octet-stream",
      cvSize: cv.size,
      status: "new",
    },
  });

  const addressText = formatNationalAddress(addr);
  const inbox = env.SMTP_FROM || "faturatrahatik@gmail.com";

  // Company inbox — the CV itself is downloaded from the admin panel.
  await sendTemplatedMail({
    to: inbox,
    subject: `طلب توظيف جديد ${number} — ${job.title}`,
    title: "وصل طلب توظيف جديد",
    greeting: "فريق التوظيف",
    paragraphs: [`قدّم ${parsed.data.fullName} على وظيفة ${job.title}. راجع الطلب وحمّل السيرة الذاتية من لوحة التوظيف.`],
    details: [
      { label: "رقم الطلب", value: number },
      { label: "الوظيفة", value: job.title },
      { label: "الاسم", value: parsed.data.fullName },
      { label: "الجوال", value: parsed.data.phone },
      { label: "البريد", value: parsed.data.email },
      { label: "العنوان الوطني", value: addressText },
      { label: "السيرة الذاتية", value: `${application.cvName} (${Math.round(cv.size / 1024)} KB)` },
    ],
    cta: { label: "فتح لوحة التوظيف", href: `${site.url}/admin/careers` },
  });

  // Applicant confirmation.
  await sendTemplatedMail({
    to: parsed.data.email,
    subject: `استلمنا طلب توظيفك ${number} — راحتك`,
    title: "وصلنا طلبك",
    greeting: `أهلاً ${parsed.data.fullName}`,
    paragraphs: [
      `شكراً لتقديمك على وظيفة ${job.title} في راحتك.`,
      "سيراجع فريقنا سيرتك الذاتية ويتواصل معك في حال ملاءمة الملف للوظيفة.",
      "احتفظ برقم الطلب للرجوع إليه عند التواصل معنا.",
    ],
    details: [
      { label: "رقم الطلب", value: number },
      { label: "الوظيفة", value: job.title },
    ],
    cta: { label: "وظائف راحتك", href: `${site.url}/careers` },
  });

  await notifyAdmins({
    title: "طلب توظيف جديد",
    body: `${parsed.data.fullName} — ${job.title} (${number})`,
    href: "/admin/careers",
    kind: "careers",
  });

  revalidatePath("/admin/careers");
  return {
    ok: true,
    number,
    message: `تم استلام طلبك برقم ${number}. سنتواصل معك عند ملاءمة الملف.`,
  };
}

/** Admin: change an application status and optionally add a note. */
export async function updateCareerApplicationStatusAction(formData: FormData) {
  await requireAdmin();
  const id = String(formData.get("id") ?? "");
  const status = String(formData.get("status") ?? "");
  const adminNote = String(formData.get("adminNote") ?? "").trim();
  if (!id || !(CAREER_STATUSES as readonly string[]).includes(status)) {
    redirect("/admin/careers?error=status");
  }

  await db.careerApplication.update({
    where: { id },
    data: { status: status as CareerStatus, adminNote: adminNote || null },
  });

  revalidatePath("/admin/careers");
  redirect("/admin/careers?saved=1");
}

/** Admin: publish a new vacancy. */
export async function createJobAction(formData: FormData) {
  await requireAdmin();
  const get = (key: string) => String(formData.get(key) ?? "").trim();
  const employmentType = get("employmentType") || "full_time";
  const schema = z.object({
    title: z.string().trim().min(3, "عنوان الوظيفة مطلوب"),
    department: z.string().trim().min(2, "القسم مطلوب"),
    city: z.string().trim().min(2, "المدينة مطلوبة"),
    employmentType: z.enum(JOB_EMPLOYMENT_TYPES),
    description: z.string().trim().min(10, "اكتب وصفاً للوظيفة"),
    requirements: z.string().trim().min(10, "اكتب المتطلبات"),
    salaryRange: z.string().trim().optional().or(z.literal("")),
    position: z.coerce.number().int().min(0).max(999).default(0),
  });

  const parsed = schema.safeParse({
    title: get("title"),
    department: get("department"),
    city: get("city"),
    employmentType,
    description: get("description"),
    requirements: get("requirements"),
    salaryRange: get("salaryRange"),
    position: get("position") || "0",
  });
  if (!parsed.success) redirect(`/admin/careers?error=${encodeURIComponent(parsed.error.issues[0]?.message ?? "data")}`);

  await db.job.create({
    data: {
      ...parsed.data,
      salaryRange: parsed.data.salaryRange || null,
      isActive: true,
    },
  });

  revalidatePath("/careers");
  revalidatePath("/admin/careers");
  redirect("/admin/careers?created=1");
}

/** Admin: open/close a vacancy without deleting its applications. */
export async function setJobActiveAction(formData: FormData) {
  await requireAdmin();
  const id = String(formData.get("id") ?? "");
  const active = String(formData.get("active") ?? "") === "1";
  if (!id) redirect("/admin/careers");

  await db.job.update({ where: { id }, data: { isActive: active } });
  revalidatePath("/careers");
  revalidatePath("/admin/careers");
  redirect("/admin/careers?saved=1");
}
