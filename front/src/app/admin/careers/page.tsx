import { Button } from "@/components/ui/button";
import { Badge } from "@/components/ui/badge";
import { Input } from "@/components/ui/input";
import { Textarea } from "@/components/ui/textarea";
import { Field, selectClass } from "@/components/forms/field";
import {
  adminCareerApplications,
  adminJobs,
  careersSummary,
} from "@/modules/careers/queries";
import {
  createJobAction,
  setJobActiveAction,
  updateCareerApplicationStatusAction,
} from "@/modules/careers/actions";
import { formatNationalAddress } from "@/lib/national-address";
import {
  CAREER_STATUSES,
  CAREER_STATUS_LABELS,
  JOB_EMPLOYMENT_LABELS,
  JOB_EMPLOYMENT_TYPES,
  type CareerStatus,
} from "@/lib/careers-training";
import { Download, Mail, Phone } from "lucide-react";

export const dynamic = "force-dynamic";

function date(value: Date) {
  return new Intl.DateTimeFormat("ar-SA", { dateStyle: "medium", timeStyle: "short" }).format(value);
}

export default async function AdminCareersPage({
  searchParams,
}: {
  searchParams: Promise<Record<string, string | string[] | undefined>>;
}) {
  const params = await searchParams;
  const pick = (key: string) => (typeof params[key] === "string" ? (params[key] as string) : "");
  const filters = { status: pick("status"), jobId: pick("job") };

  const [applications, jobs, summary] = await Promise.all([
    adminCareerApplications(filters),
    adminJobs(),
    careersSummary(),
  ]);

  return (
    <div className="space-y-8">
      <div>
        <h1 className="text-2xl font-bold">التوظيف</h1>
        <p className="text-sm text-muted-foreground">
          طلبات المتقدمين والسير الذاتية، وإدارة الوظائف المعلنة في موقع راحتك.
        </p>
      </div>

      {pick("saved") ? (
        <p className="rounded-lg border border-primary/30 bg-primary/5 px-4 py-3 text-sm text-primary">تم الحفظ بنجاح.</p>
      ) : null}
      {pick("created") ? (
        <p className="rounded-lg border border-primary/30 bg-primary/5 px-4 py-3 text-sm text-primary">تمت إضافة الوظيفة ونشرها.</p>
      ) : null}
      {pick("error") ? (
        <p className="rounded-lg border border-destructive/30 bg-destructive/5 px-4 py-3 text-sm text-destructive">
          حدث خطأ: {pick("error")}
        </p>
      ) : null}

      <section className="grid gap-3 sm:grid-cols-3 lg:grid-cols-6">
        <div className="rounded-xl border border-border bg-card p-4">
          <p className="text-xs text-muted-foreground">إجمالي الطلبات</p>
          <p className="mt-1 text-2xl font-bold tabular-nums">{summary.total}</p>
        </div>
        {CAREER_STATUSES.map((status) => (
          <div key={status} className="rounded-xl border border-border bg-card p-4">
            <p className="text-xs text-muted-foreground">{CAREER_STATUS_LABELS[status]}</p>
            <p className="mt-1 text-2xl font-bold tabular-nums">{summary.byStatus[status] ?? 0}</p>
          </div>
        ))}
      </section>

      <section className="space-y-3">
        <h2 className="text-lg font-semibold">طلبات المتقدمين ({applications.length})</h2>

        <form method="get" className="grid gap-3 rounded-xl border border-border bg-card p-4 sm:grid-cols-3">
          <div>
            <label htmlFor="filter-status" className="mb-1 block text-xs font-medium text-muted-foreground">الحالة</label>
            <select id="filter-status" name="status" defaultValue={filters.status} className={selectClass + " h-9 text-xs"}>
              <option value="">كل الحالات</option>
              {CAREER_STATUSES.map((status) => (
                <option key={status} value={status}>{CAREER_STATUS_LABELS[status]}</option>
              ))}
            </select>
          </div>
          <div>
            <label htmlFor="filter-job" className="mb-1 block text-xs font-medium text-muted-foreground">الوظيفة</label>
            <select id="filter-job" name="job" defaultValue={filters.jobId} className={selectClass + " h-9 text-xs"}>
              <option value="">كل الوظائف</option>
              {jobs.map((job) => (
                <option key={job.id} value={job.id}>{job.title}</option>
              ))}
            </select>
          </div>
          <div className="flex items-end gap-2">
            <Button type="submit" size="sm" variant="outline">تصفية</Button>
            <Button type="reset" size="sm" variant="ghost" render={<a href="/admin/careers" />}>مسح</Button>
          </div>
        </form>

        {applications.length === 0 ? (
          <p className="rounded-xl border border-dashed p-8 text-center text-sm text-muted-foreground">
            لا توجد طلبات مطابقة.
          </p>
        ) : (
          <div className="space-y-3">
            {applications.map((application) => (
              <div key={application.id} className="rounded-xl border border-border bg-card p-4">
                <div className="flex flex-wrap items-start justify-between gap-3">
                  <div className="min-w-0">
                    <p className="font-semibold">
                      {application.fullName}{" "}
                      <span className="text-xs font-normal text-muted-foreground" dir="ltr">{application.number}</span>
                    </p>
                    <p className="mt-1 text-xs text-muted-foreground">
                      {application.job.title} · {application.job.department} · {date(application.createdAt)}
                    </p>
                    <p className="mt-1 flex flex-wrap gap-x-4 gap-y-1 text-xs text-muted-foreground">
                      <span className="inline-flex items-center gap-1"><Phone className="size-3" />{application.phone}</span>
                      <span className="inline-flex items-center gap-1"><Mail className="size-3" />{application.email}</span>
                    </p>
                    <p className="mt-2 max-w-3xl text-xs leading-6 text-muted-foreground">
                      {formatNationalAddress({
                        city: application.city,
                        district: application.district,
                        street: application.street,
                        buildingNumber: application.buildingNumber,
                        postalCode: application.postalCode,
                        additionalNumber: application.additionalNumber ?? "",
                        shortAddress: application.shortAddress,
                      })}
                    </p>
                    <div className="mt-2 flex flex-wrap gap-x-4 text-xs text-muted-foreground">
                      {application.nationalId ? <span>الهوية: {application.nationalId}</span> : null}
                      {application.experienceYears ? <span>الخبرة: {application.experienceYears} سنة</span> : null}
                      {application.expectedSalary ? <span>المتوقع: {application.expectedSalary} ر.س</span> : null}
                      {application.availableFrom ? <span>التوفر: {application.availableFrom}</span> : null}
                    </div>
                    {application.notes ? <p className="mt-2 text-xs text-muted-foreground">ملاحظات: {application.notes}</p> : null}
                    {application.adminNote ? (
                      <p className="mt-2 rounded bg-secondary/60 px-2 py-1 text-xs text-foreground">ملاحظة الإدارة: {application.adminNote}</p>
                    ) : null}
                  </div>

                  <div className="flex flex-col items-end gap-2">
                    <Badge variant="outline">
                      {CAREER_STATUS_LABELS[application.status as CareerStatus] ?? application.status}
                    </Badge>
                    <a
                      href={`/api/admin/careers/cv/${application.id}`}
                      className="inline-flex items-center gap-1.5 rounded-md bg-primary px-3 py-1.5 text-xs font-semibold text-primary-foreground hover:bg-primary/90"
                    >
                      <Download className="size-3.5" />
                      تحميل السيرة الذاتية
                    </a>
                    <p className="text-[11px] text-muted-foreground">{application.cvName} · {Math.round(application.cvSize / 1024)} KB</p>
                    <form action={updateCareerApplicationStatusAction} className="flex flex-wrap items-center justify-end gap-2">
                      <input type="hidden" name="id" value={application.id} />
                      <select name="status" defaultValue={application.status} className={selectClass + " h-8 w-32 text-xs"}>
                        {CAREER_STATUSES.map((status) => (
                          <option key={status} value={status}>{CAREER_STATUS_LABELS[status]}</option>
                        ))}
                      </select>
                      <Input name="adminNote" defaultValue={application.adminNote ?? ""} placeholder="ملاحظة داخلية" className="h-8 w-36 text-xs" />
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
          <h2 className="text-lg font-semibold">الوظائف المعلنة ({jobs.length})</h2>
          <p className="text-xs text-muted-foreground">أضف وظيفة أو أغلقها دون حذف طلبات المتقدمين.</p>
        </div>

        <div className="space-y-2">
          {jobs.map((job) => (
            <div key={job.id} className="flex flex-wrap items-center justify-between gap-3 rounded-lg border border-border p-3">
              <div>
                <p className="text-sm font-semibold">
                  {job.title}{" "}
                  <span className="text-xs font-normal text-muted-foreground">— {job.department} · {job.city}</span>
                </p>
                <p className="mt-0.5 text-[11px] text-muted-foreground">
                  {(JOB_EMPLOYMENT_LABELS[job.employmentType as keyof typeof JOB_EMPLOYMENT_LABELS] ?? job.employmentType)}
                  {" · "}{job._count.applications} طلب
                </p>
              </div>
              <form action={setJobActiveAction}>
                <input type="hidden" name="id" value={job.id} />
                <input type="hidden" name="active" value={job.isActive ? "0" : "1"} />
                <Button type="submit" size="sm" variant={job.isActive ? "outline" : "default"}>
                  {job.isActive ? "إغلاق الوظيفة" : "إعادة النشر"}
                </Button>
              </form>
            </div>
          ))}
        </div>

        <form action={createJobAction} className="grid gap-3 border-t border-border pt-4 sm:grid-cols-2">
          <Field label="عنوان الوظيفة" htmlFor="new-job-title" required>
            <Input id="new-job-title" name="title" required placeholder="أخصائي تشغيل وصيانة" />
          </Field>
          <Field label="القسم" htmlFor="new-job-department" required>
            <Input id="new-job-department" name="department" required placeholder="التشغيل والصيانة" />
          </Field>
          <Field label="المدينة" htmlFor="new-job-city" required>
            <Input id="new-job-city" name="city" required defaultValue="الرياض" />
          </Field>
          <Field label="نوع الدوام" htmlFor="new-job-type" required>
            <select id="new-job-type" name="employmentType" className={selectClass} defaultValue="full_time" required>
              {JOB_EMPLOYMENT_TYPES.map((type) => (
                <option key={type} value={type}>{JOB_EMPLOYMENT_LABELS[type]}</option>
              ))}
            </select>
          </Field>
          <Field label="نطاق الراتب" htmlFor="new-job-salary" hint="اختياري">
            <Input id="new-job-salary" name="salaryRange" placeholder="4,500 - 6,000 ر.س" />
          </Field>
          <Field label="الترتيب" htmlFor="new-job-position" hint="الأقل يظهر أولاً">
            <Input id="new-job-position" name="position" type="number" min={0} defaultValue={10} dir="ltr" />
          </Field>
          <Field label="وصف الوظيفة" htmlFor="new-job-description" required className="sm:col-span-2">
            <Textarea id="new-job-description" name="description" rows={3} required placeholder="مسؤوليات ومهام الوظيفة" />
          </Field>
          <Field label="المتطلبات" htmlFor="new-job-requirements" required className="sm:col-span-2">
            <Textarea id="new-job-requirements" name="requirements" rows={3} required placeholder="الخبرة والمهارات المطلوبة" />
          </Field>
          <div className="sm:col-span-2">
            <Button type="submit"><span>إضافة ونشر الوظيفة</span></Button>
          </div>
        </form>
      </section>
    </div>
  );
}
