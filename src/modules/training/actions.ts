"use server";

import { revalidatePath } from "next/cache";
import { redirect } from "next/navigation";
import { Prisma } from "@prisma/client";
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
  TRAINING_CATEGORIES,
  TRAINING_MODES,
  TRAINING_STATUSES,
  type TrainingStatus,
} from "@/lib/careers-training";

export type EnrollmentState = { ok: boolean; message?: string; number?: string };

const enrollmentSchema = z.object({
  courseId: z.string().min(1, "اختر الدورة"),
  fullName: z.string().trim().min(3, "اكتب الاسم كاملاً"),
  email: z.string().trim().toLowerCase().email("أدخل بريداً إلكترونياً صحيحاً"),
  phone: z.string().trim().regex(/^(?:05\d{8}|\+\d{7,15})$/, "أدخل رقم جوال صحيح"),
  organization: z.string().trim().optional().or(z.literal("")),
  address: nationalAddressSchema,
  notes: z.string().trim().max(2000).optional().or(z.literal("")),
});

/** Public: enroll a participant. Seats are checked inside a serializable transaction. */
export async function submitTrainingEnrollment(
  _state: EnrollmentState,
  formData: FormData,
): Promise<EnrollmentState> {
  const parsed = enrollmentSchema.safeParse({
    courseId: formData.get("courseId") ?? "",
    fullName: formData.get("fullName") ?? "",
    email: formData.get("email") ?? "",
    phone: normalizePhone(formData.get("phone"), formData.get("phone-local")),
    organization: formData.get("organization") ?? "",
    address: readNationalAddress(formData),
    notes: formData.get("notes") ?? "",
  });

  if (!parsed.success) {
    return { ok: false, message: parsed.error.issues[0]?.message ?? "تحقق من البيانات" };
  }

  const number = reference("TRN");
  const addr = parsed.data.address;
  const user = await getSessionUser();

  let result:
    | { kind: "missing" }
    | { kind: "full" }
    | { kind: "duplicate" }
    | { kind: "ok"; courseTitle: string };

  try {
    result = await db.$transaction(
      async (tx) => {
        const course = await tx.trainingCourse.findUnique({
          where: { id: parsed.data.courseId },
          select: { id: true, title: true, seats: true, isActive: true },
        });
        if (!course || !course.isActive) return { kind: "missing" as const };

        const taken = await tx.trainingEnrollment.count({
          where: { courseId: course.id, status: { not: "cancelled" } },
        });
        if (taken >= course.seats) return { kind: "full" as const };

        const duplicate = await tx.trainingEnrollment.findFirst({
          where: {
            courseId: course.id,
            email: parsed.data.email,
            status: { not: "cancelled" },
          },
          select: { id: true },
        });
        if (duplicate) return { kind: "duplicate" as const };

        await tx.trainingEnrollment.create({
          data: {
            number,
            courseId: course.id,
            userId: user?.id ?? null,
            fullName: parsed.data.fullName,
            email: parsed.data.email,
            phone: parsed.data.phone,
            organization: parsed.data.organization || null,
            city: addr.city,
            district: addr.district,
            street: addr.street,
            buildingNumber: addr.buildingNumber,
            postalCode: addr.postalCode,
            additionalNumber: addr.additionalNumber || null,
            shortAddress: addr.shortAddress,
            notes: parsed.data.notes || null,
            status: "new",
          },
        });

        // Keep the denormalized counter in sync with the real registrations.
        await tx.trainingCourse.update({ where: { id: course.id }, data: { booked: taken + 1 } });
        return { kind: "ok" as const, courseTitle: course.title };
      },
      { isolationLevel: Prisma.TransactionIsolationLevel.Serializable },
    );
  } catch {
    return { ok: false, message: "تعذر تسجيلك الآن، حاول مرة أخرى بعد قليل." };
  }

  if (result.kind === "missing") return { ok: false, message: "هذه الدورة غير متاحة حالياً" };
  if (result.kind === "full") return { ok: false, message: "اكتملت مقاعد هذه الدورة. اختر دورة أخرى." };
  if (result.kind === "duplicate") return { ok: false, message: "سبق تسجيل هذا البريد في هذه الدورة." };

  const addressText = formatNationalAddress(addr);
  const inbox = env.SMTP_FROM || "faturatrahatik@gmail.com";

  await sendTemplatedMail({
    to: inbox,
    subject: `تسجيل تدريب جديد ${number} — ${result.courseTitle}`,
    title: "وصل تسجيل تدريب جديد",
    greeting: "فريق التدريب",
    paragraphs: [`سجّل ${parsed.data.fullName} في دورة ${result.courseTitle}. راجع الطلب وأكّد الحضور من لوحة التدريب.`],
    details: [
      { label: "رقم التسجيل", value: number },
      { label: "الدورة", value: result.courseTitle },
      { label: "الاسم", value: parsed.data.fullName },
      { label: "الجوال", value: parsed.data.phone },
      { label: "البريد", value: parsed.data.email },
      { label: "الجهة", value: parsed.data.organization || "—" },
      { label: "العنوان الوطني", value: addressText },
    ],
    cta: { label: "فتح لوحة التدريب", href: `${site.url}/admin/training` },
  });

  await sendTemplatedMail({
    to: parsed.data.email,
    subject: `استلمنا تسجيلك في دورة ${result.courseTitle} — راحتك`,
    title: "تم استلام تسجيلك",
    greeting: `أهلاً ${parsed.data.fullName}`,
    paragraphs: [
      `استلمنا طلب تسجيلك في دورة ${result.courseTitle}، وسيتواصل معك فريق التدريب لتأكيد الحضور وإرسال التفاصيل.`,
      "احتفظ برقم التسجيل للرجوع إليه عند التواصل معنا.",
    ],
    details: [
      { label: "رقم التسجيل", value: number },
      { label: "الدورة", value: result.courseTitle },
    ],
    cta: { label: "دورات راحتك", href: `${site.url}/training` },
  });

  await notifyAdmins({
    title: "تسجيل تدريب جديد",
    body: `${parsed.data.fullName} — ${result.courseTitle} (${number})`,
    href: "/admin/training",
    kind: "training",
  });

  revalidatePath("/admin/training");
  return {
    ok: true,
    number,
    message: `تم تسجيلك برقم ${number}. سنتواصل معك لتأكيد الحضور.`,
  };
}

/** Admin: change an enrollment status; keeps the seat counter accurate. */
export async function updateTrainingEnrollmentStatusAction(formData: FormData) {
  await requireAdmin();
  const id = String(formData.get("id") ?? "");
  const status = String(formData.get("status") ?? "");
  const adminNote = String(formData.get("adminNote") ?? "").trim();
  if (!id || !(TRAINING_STATUSES as readonly string[]).includes(status)) {
    redirect("/admin/training?error=status");
  }

  const current = await db.trainingEnrollment.findUnique({
    where: { id },
    select: { status: true, courseId: true },
  });
  if (!current) redirect("/admin/training?error=missing");

  await db.trainingEnrollment.update({
    where: { id },
    data: { status: status as TrainingStatus, adminNote: adminNote || null },
  });

  const wasCancelled = current.status === "cancelled";
  const nowCancelled = status === "cancelled";
  if (wasCancelled !== nowCancelled) {
    await db.trainingCourse.update({
      where: { id: current.courseId },
      data: { booked: { increment: nowCancelled ? -1 : 1 } },
    });
  }

  revalidatePath("/admin/training");
  revalidatePath("/training");
  redirect("/admin/training?saved=1");
}

/** Admin: publish a new training course. */
export async function createCourseAction(formData: FormData) {
  await requireAdmin();
  const get = (key: string) => String(formData.get(key) ?? "").trim();
  const schema = z.object({
    title: z.string().trim().min(3, "عنوان الدورة مطلوب"),
    category: z.enum(TRAINING_CATEGORIES),
    description: z.string().trim().min(10, "اكتب وصفاً للدورة"),
    duration: z.string().trim().min(2, "مدة الدورة مطلوبة"),
    mode: z.enum(TRAINING_MODES),
    city: z.string().trim().min(2, "المدينة مطلوبة"),
    venue: z.string().trim().optional().or(z.literal("")),
    startDate: z.string().trim().optional().or(z.literal("")),
    price: z.coerce.number().int().min(0).default(0),
    seats: z.coerce.number().int().min(1).max(1000).default(20),
    position: z.coerce.number().int().min(0).max(999).default(0),
  });

  const parsed = schema.safeParse({
    title: get("title"),
    category: get("category") || "general",
    description: get("description"),
    duration: get("duration"),
    mode: get("mode") || "onsite",
    city: get("city"),
    venue: get("venue"),
    startDate: get("startDate"),
    price: get("price") || "0",
    seats: get("seats") || "20",
    position: get("position") || "0",
  });
  if (!parsed.success) redirect(`/admin/training?error=${encodeURIComponent(parsed.error.issues[0]?.message ?? "data")}`);

  await db.trainingCourse.create({
    data: {
      ...parsed.data,
      startDate: parsed.data.startDate ? new Date(parsed.data.startDate) : null,
      venue: parsed.data.venue || null,
      isActive: true,
      booked: 0,
    },
  });

  revalidatePath("/training");
  revalidatePath("/admin/training");
  redirect("/admin/training?created=1");
}

/** Admin: open/close a course without deleting registrations. */
export async function setCourseActiveAction(formData: FormData) {
  await requireAdmin();
  const id = String(formData.get("id") ?? "");
  const active = String(formData.get("active") ?? "") === "1";
  if (!id) redirect("/admin/training");

  await db.trainingCourse.update({ where: { id }, data: { isActive: active } });
  revalidatePath("/training");
  revalidatePath("/admin/training");
  redirect("/admin/training?saved=1");
}
