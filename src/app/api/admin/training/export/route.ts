import { db } from "@/lib/db";
import { requireAdmin } from "@/lib/session";
import { TRAINING_STATUS_LABELS, type TrainingStatus } from "@/lib/careers-training";

export const dynamic = "force-dynamic";

/** Admin-only CSV export of every training registration (Arabic-safe BOM). */
export async function GET() {
  try {
    await requireAdmin();
  } catch {
    return new Response("Unauthorized", { status: 401 });
  }

  const rows = await db.trainingEnrollment.findMany({
    orderBy: { createdAt: "desc" },
    include: { course: { select: { title: true } } },
  });

  const esc = (value: unknown) => `"${String(value ?? "").replace(/"/g, '""')}"`;
  const header = [
    "رقم التسجيل", "الدورة", "الاسم", "الجوال", "البريد الإلكتروني", "الجهة",
    "المدينة", "الحي", "الشارع", "رقم المبنى", "الرمز البريدي", "الرقم الإضافي",
    "العنوان الوطني المختصر", "الحالة", "ملاحظات الإدارة", "التاريخ",
  ];

  const lines = [
    header.map(esc).join(","),
    ...rows.map((row) =>
      [
        row.number,
        row.course.title,
        row.fullName,
        row.phone,
        row.email,
        row.organization,
        row.city,
        row.district,
        row.street,
        row.buildingNumber,
        row.postalCode,
        row.additionalNumber,
        row.shortAddress,
        TRAINING_STATUS_LABELS[row.status as TrainingStatus] ?? row.status,
        row.adminNote,
        row.createdAt.toISOString(),
      ]
        .map(esc)
        .join(","),
    ),
  ];

  return new Response(`\uFEFF${lines.join("\r\n")}`, {
    headers: {
      "Content-Type": "text/csv; charset=utf-8",
      "Content-Disposition": 'attachment; filename="training-enrollments.csv"',
      "Cache-Control": "no-store",
    },
  });
}
