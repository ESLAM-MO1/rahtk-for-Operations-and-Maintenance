import { Button } from "@/components/ui/button";
import { Badge } from "@/components/ui/badge";
import { Input } from "@/components/ui/input";
import { Textarea } from "@/components/ui/textarea";
import { Field, selectClass } from "@/components/forms/field";
import {
  adminCourses,
  adminTrainingEnrollments,
  trainingSummary,
} from "@/modules/training/queries";
import {
  createCourseAction,
  setCourseActiveAction,
  updateTrainingEnrollmentStatusAction,
} from "@/modules/training/actions";
import { formatNationalAddress } from "@/lib/national-address";
import { formatSar } from "@/lib/money";
import {
  TRAINING_CATEGORIES,
  TRAINING_CATEGORY_LABELS,
  TRAINING_MODES,
  TRAINING_MODE_LABELS,
  TRAINING_STATUSES,
  TRAINING_STATUS_LABELS,
  type TrainingMode,
  type TrainingStatus,
} from "@/lib/careers-training";
import { Download, Mail, Phone } from "lucide-react";

export const dynamic = "force-dynamic";

function date(value: Date | null) {
  if (!value) return "—";
  return new Intl.DateTimeFormat("ar-SA", { dateStyle: "medium" }).format(value);
}

export default async function AdminTrainingPage({
  searchParams,
}: {
  searchParams: Promise<Record<string, string | string[] | undefined>>;
}) {
  const params = await searchParams;
  const pick = (key: string) => (typeof params[key] === "string" ? (params[key] as string) : "");
  const filters = { status: pick("status"), courseId: pick("course") };

  const [enrollments, courses, summary] = await Promise.all([
    adminTrainingEnrollments(filters),
    adminCourses(),
    trainingSummary(),
  ]);

  return (
    <div className="space-y-8">
      <div className="flex flex-wrap items-start justify-between gap-3">
        <div>
          <h1 className="text-2xl font-bold">التدريب</h1>
          <p className="text-sm text-muted-foreground">
            تسجيلات المتدربين والمقاعد وإدارة الدورات التدريبية.
          </p>
        </div>
        <a
          href="/api/admin/training/export"
          className="inline-flex items-center gap-2 rounded-lg border border-border bg-card px-4 py-2 text-sm font-semibold hover:bg-secondary/60"
        >
          <Download className="size-4" />
          تصدير CSV
        </a>
      </div>

      {pick("saved") ? (
        <p className="rounded-lg border border-primary/30 bg-primary/5 px-4 py-3 text-sm text-primary">تم الحفظ بنجاح.</p>
      ) : null}
      {pick("created") ? (
        <p className="rounded-lg border border-primary/30 bg-primary/5 px-4 py-3 text-sm text-primary">تمت إضافة الدورة ونشرها.</p>
      ) : null}
      {pick("error") ? (
        <p className="rounded-lg border border-destructive/30 bg-destructive/5 px-4 py-3 text-sm text-destructive">
          حدث خطأ: {pick("error")}
        </p>
      ) : null}

      <section className="grid gap-3 sm:grid-cols-3 lg:grid-cols-7">
        <div className="rounded-xl border border-border bg-card p-4">
          <p className="text-xs text-muted-foreground">الدورات النشطة</p>
          <p className="mt-1 text-2xl font-bold tabular-nums">{summary.courseCount}</p>
        </div>
        <div className="rounded-xl border border-border bg-card p-4">
          <p className="text-xs text-muted-foreground">إجمالي التسجيلات</p>
          <p className="mt-1 text-2xl font-bold tabular-nums">{summary.total}</p>
        </div>
        {TRAINING_STATUSES.map((status) => (
          <div key={status} className="rounded-xl border border-border bg-card p-4">
            <p className="text-xs text-muted-foreground">{TRAINING_STATUS_LABELS[status]}</p>
            <p className="mt-1 text-2xl font-bold tabular-nums">{summary.byStatus[status] ?? 0}</p>
          </div>
        ))}
      </section>

      <section className="space-y-3">
        <h2 className="text-lg font-semibold">التسجيلات ({enrollments.length})</h2>

        <form method="get" className="grid gap-3 rounded-xl border border-border bg-card p-4 sm:grid-cols-3">
          <div>
            <label htmlFor="filter-status" className="mb-1 block text-xs font-medium text-muted-foreground">الحالة</label>
            <select id="filter-status" name="status" defaultValue={filters.status} className={selectClass + " h-9 text-xs"}>
              <option value="">كل الحالات</option>
              {TRAINING_STATUSES.map((status) => (
                <option key={status} value={status}>{TRAINING_STATUS_LABELS[status]}</option>
              ))}
            </select>
          </div>
          <div>
            <label htmlFor="filter-course" className="mb-1 block text-xs font-medium text-muted-foreground">الدورة</label>
            <select id="filter-course" name="course" defaultValue={filters.courseId} className={selectClass + " h-9 text-xs"}>
              <option value="">كل الدورات</option>
              {courses.map((course) => (
                <option key={course.id} value={course.id}>{course.title}</option>
              ))}
            </select>
          </div>
          <div className="flex items-end gap-2">
            <Button type="submit" size="sm" variant="outline">تصفية</Button>
            <Button type="reset" size="sm" variant="ghost" render={<a href="/admin/training" />}>مسح</Button>
          </div>
        </form>

        {enrollments.length === 0 ? (
          <p className="rounded-xl border border-dashed p-8 text-center text-sm text-muted-foreground">
            لا توجد تسجيلات مطابقة.
          </p>
        ) : (
          <div className="space-y-3">
            {enrollments.map((enrollment) => (
              <div key={enrollment.id} className="rounded-xl border border-border bg-card p-4">
                <div className="flex flex-wrap items-start justify-between gap-3">
                  <div className="min-w-0">
                    <p className="font-semibold">
                      {enrollment.fullName}{" "}
                      <span className="text-xs font-normal text-muted-foreground" dir="ltr">{enrollment.number}</span>
                    </p>
                    <p className="mt-1 text-xs text-muted-foreground">
                      {enrollment.course.title} · {date(enrollment.createdAt)}
                    </p>
                    <p className="mt-1 flex flex-wrap gap-x-4 gap-y-1 text-xs text-muted-foreground">
                      <span className="inline-flex items-center gap-1"><Phone className="size-3" />{enrollment.phone}</span>
                      <span className="inline-flex items-center gap-1"><Mail className="size-3" />{enrollment.email}</span>
                      {enrollment.organization ? <span>{enrollment.organization}</span> : null}
                    </p>
                    <p className="mt-2 max-w-3xl text-xs leading-6 text-muted-foreground">
                      {formatNationalAddress({
                        city: enrollment.city,
                        district: enrollment.district,
                        street: enrollment.street,
                        buildingNumber: enrollment.buildingNumber,
                        postalCode: enrollment.postalCode,
                        additionalNumber: enrollment.additionalNumber ?? "",
                        shortAddress: enrollment.shortAddress,
                      })}
                    </p>
                    {enrollment.notes ? <p className="mt-2 text-xs text-muted-foreground">ملاحظات: {enrollment.notes}</p> : null}
                    {enrollment.adminNote ? (
                      <p className="mt-2 rounded bg-secondary/60 px-2 py-1 text-xs text-foreground">ملاحظة الإدارة: {enrollment.adminNote}</p>
                    ) : null}
                  </div>

                  <div className="flex flex-col items-end gap-2">
                    <Badge variant="outline">
                      {TRAINING_STATUS_LABELS[enrollment.status as TrainingStatus] ?? enrollment.status}
                    </Badge>
                    <form action={updateTrainingEnrollmentStatusAction} className="flex flex-wrap items-center justify-end gap-2">
                      <input type="hidden" name="id" value={enrollment.id} />
                      <select name="status" defaultValue={enrollment.status} className={selectClass + " h-8 w-32 text-xs"}>
                        {TRAINING_STATUSES.map((status) => (
                          <option key={status} value={status}>{TRAINING_STATUS_LABELS[status]}</option>
                        ))}
                      </select>
                      <Input name="adminNote" defaultValue={enrollment.adminNote ?? ""} placeholder="ملاحظة داخلية" className="h-8 w-36 text-xs" />
                      <Button type="submit" size="sm" variant="outline">حفظ</Button>
                    </form>
                  </div>
                </div>
              </div>
            ))}
          </div>
        )}
      </section>

      <section className="space-y-4 rounded-2xl border border-border bg-card p-5">
        <div>
          <h2 className="text-lg font-semibold">الدورات ({courses.length})</h2>
          <p className="text-xs text-muted-foreground">المقاعد المحجوزة تُحسب تلقائياً من التسجيلات غير الملغية.</p>
        </div>

        <div className="space-y-2">
          {courses.map((course) => (
            <div key={course.id} className="flex flex-wrap items-center justify-between gap-3 rounded-lg border border-border p-3">
              <div>
                <p className="text-sm font-semibold">{course.title}</p>
                <p className="mt-0.5 text-[11px] text-muted-foreground">
                  {TRAINING_CATEGORY_LABELS[course.category] ?? course.category} ·{" "}
                  {TRAINING_MODE_LABELS[course.mode as TrainingMode] ?? course.mode} ·{" "}
                  {course.duration} · {course.price > 0 ? formatSar(course.price) : "مجاني"}
                </p>
                <p className="mt-0.5 text-[11px] text-muted-foreground">
                  {course.activeCount} / {course.seats} مقعد محجوز · {date(course.startDate)}
                </p>
              </div>
              <form action={setCourseActiveAction}>
                <input type="hidden" name="id" value={course.id} />
                <input type="hidden" name="active" value={course.isActive ? "0" : "1"} />
                <Button type="submit" size="sm" variant={course.isActive ? "outline" : "default"}>
                  {course.isActive ? "إغلاق الدورة" : "إعادة النشر"}
                </Button>
              </form>
            </div>
          ))}
        </div>

        <form action={createCourseAction} className="grid gap-3 border-t border-border pt-4 sm:grid-cols-2">
          <Field label="عنوان الدورة" htmlFor="new-course-title" required>
            <Input id="new-course-title" name="title" required placeholder="أساسيات النظافة المؤسسية" />
          </Field>
          <Field label="التصنيف" htmlFor="new-course-category" required>
            <select id="new-course-category" name="category" className={selectClass} defaultValue="general" required>
              {TRAINING_CATEGORIES.map((category) => (
                <option key={category} value={category}>{TRAINING_CATEGORY_LABELS[category]}</option>
              ))}
            </select>
          </Field>
          <Field label="المدة" htmlFor="new-course-duration" required>
            <Input id="new-course-duration" name="duration" required placeholder="يومان" />
          </Field>
          <Field label="النمط" htmlFor="new-course-mode" required>
            <select id="new-course-mode" name="mode" className={selectClass} defaultValue="onsite" required>
              {TRAINING_MODES.map((mode) => (
                <option key={mode} value={mode}>{TRAINING_MODE_LABELS[mode]}</option>
              ))}
            </select>
          </Field>
          <Field label="المدينة" htmlFor="new-course-city" required>
            <Input id="new-course-city" name="city" required defaultValue="الرياض" />
          </Field>
          <Field label="المكان" htmlFor="new-course-venue" hint="اختياري">
            <Input id="new-course-venue" name="venue" placeholder="مقر راحتك - الرياض" />
          </Field>
          <Field label="تاريخ البداية" htmlFor="new-course-date" hint="اختياري">
            <Input id="new-course-date" name="startDate" type="date" dir="ltr" />
          </Field>
          <Field label="السعر (ريال)" htmlFor="new-course-price">
            <Input id="new-course-price" name="price" type="number" min={0} defaultValue={0} dir="ltr" />
          </Field>
          <Field label="عدد المقاعد" htmlFor="new-course-seats">
            <Input id="new-course-seats" name="seats" type="number" min={1} defaultValue={20} dir="ltr" />
          </Field>
          <Field label="الترتيب" htmlFor="new-course-position">
            <Input id="new-course-position" name="position" type="number" min={0} defaultValue={10} dir="ltr" />
          </Field>
          <Field label="وصف الدورة" htmlFor="new-course-description" required className="sm:col-span-2">
            <Textarea id="new-course-description" name="description" rows={3} required placeholder="محتوى الدورة ومخرجاتها" />
          </Field>
          <div className="sm:col-span-2">
            <Button type="submit"><span>إضافة ونشر الدورة</span></Button>
          </div>
        </form>
      </section>
    </div>
  );
}
