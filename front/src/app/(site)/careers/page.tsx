import type { Metadata } from "next";
import { MessageCircle, Phone } from "lucide-react";
import { CareerApplicationForm } from "@/components/forms/career-application-form";
import { publicJobs } from "@/modules/careers/queries";
import { getContactInfo } from "@/modules/content/queries";
import { JOB_EMPLOYMENT_LABELS } from "@/lib/careers-training";

export const metadata: Metadata = {
  title: "الوظائف والتوظيف",
  description: "وظائف راحتك للتشغيل والصيانة — قدّم سيرتك الذاتية وتعرّف على المطلوب والراتب قبل التقديم.",
};

export const dynamic = "force-dynamic";

const steps = [
  {
    title: "إرسال السيرة الذاتية",
    text: "أرفق ملفك من الاستمارة أدناه. وإن لم تكن لديك خبرة سابقة في المجال نفسه، اذكر أعمالك السابقة ليطّلع عليها فريق التوظيف.",
  },
  {
    title: "مكالمة قصيرة",
    text: "نتحدث نحو عشر دقائق عن خبرتك، ونظام العمل المناسب لك، والمنطقة التي تفضّل العمل فيها.",
  },
  {
    title: "رد واضح",
    text: "نُبلّغك بالقرار دون انتظار طويل. وإذا لزم الأمر، نحدّد موعد مقابلة في الموقع عند تواصلنا معك.",
  },
];

export default async function CareersPage({
  searchParams,
}: {
  searchParams: Promise<Record<string, string | string[] | undefined>>;
}) {
  const params = await searchParams;
  const requested = typeof params.job === "string" ? params.job : "";
  const contact = await getContactInfo();
  const jobs = await publicJobs();
  const selected = jobs.some((job) => job.id === requested) ? requested : (jobs[0]?.id ?? "");

  return (
    <div className="mx-auto max-w-5xl space-y-12 px-4 py-10">
      <header className="max-w-3xl space-y-4">
        <p className="text-xs font-semibold text-primary">وظائف راحتك</p>
        <h1 className="text-3xl font-bold leading-tight sm:text-4xl">فرص عمل في راحتك للتشغيل والصيانة</h1>
        <p className="text-base leading-8 text-muted-foreground">
          نعمل في مجالات التنظيف والتشغيل والصيانة، ونبحث عن من ينضم إلى فرقنا. قبل التقديم، تجد في كل إعلان
          طبيعة العمل والمؤهلات المطلوبة والراتب. ولأي استفسار، تواصل معنا عبر الأرقام الواردة في نهاية الصفحة.
        </p>
      </header>

      <section className="border-y border-border py-6">
        <h2 className="mb-5 text-sm font-bold">خطوات التقديم</h2>
        <div className="grid gap-0 md:grid-cols-3">
          {steps.map((step, index) => (
            <div key={step.title} className="border-border py-4 md:px-6 md:first:ps-0 md:last:pe-0 md:[&:not(:first-child)]:border-s">
              <p className="text-xs font-bold tabular-nums text-primary">0{index + 1}</p>
              <p className="mt-2 text-sm font-semibold">{step.title}</p>
              <p className="mt-1.5 text-sm leading-7 text-muted-foreground">{step.text}</p>
            </div>
          ))}
        </div>
      </section>

      <section className="space-y-4">
        <div className="flex flex-wrap items-end justify-between gap-2">
          <h2 className="text-xl font-bold">الوظائف المتاحة ({jobs.length})</h2>
          <p className="text-xs text-muted-foreground">اختر الوظيفة لتُفتح استمارة التقديم أدناه.</p>
        </div>

        {jobs.length === 0 ? (
          <p className="rounded-xl border border-dashed p-10 text-center text-sm text-muted-foreground">
            لا توجد وظائف متاحة حالياً. تابع الصفحة لاحقاً.
          </p>
        ) : (
          <div className="overflow-hidden rounded-xl border border-border bg-card">
            {jobs.map((job, index) => {
              const isSelected = job.id === selected;
              return (
                <article
                  key={job.id}
                  className={`border-b border-border last:border-b-0 ${isSelected ? "bg-primary/5" : ""}`}
                >
                  <div className="flex flex-wrap items-start gap-4 p-5 sm:p-6">
                    <span className="mt-0.5 text-xs font-bold tabular-nums text-muted-foreground">
                      {String(index + 1).padStart(2, "0")}
                    </span>
                    <div className="min-w-0 flex-1">
                      <div className="flex flex-wrap items-center gap-x-3 gap-y-1">
                        <h3 className="text-lg font-bold">{job.title}</h3>
                        <span className="text-xs text-muted-foreground">{job.department}</span>
                      </div>
                      <p className="mt-2 text-xs text-muted-foreground">
                        {job.city} ·{" "}
                        {JOB_EMPLOYMENT_LABELS[job.employmentType as keyof typeof JOB_EMPLOYMENT_LABELS] ?? job.employmentType}
                        {job.salaryRange ? ` · ${job.salaryRange}` : ""}
                      </p>
                      <p className="mt-3 text-sm leading-7 text-muted-foreground">{job.description}</p>
                      <p className="mt-2 text-xs leading-6 text-muted-foreground">
                        <span className="font-semibold text-foreground">المتطلبات: </span>
                        {job.requirements}
                      </p>
                      <a
                        href={`/careers?job=${encodeURIComponent(job.id)}#apply`}
                        className={`mt-4 inline-flex items-center gap-1 text-sm font-semibold underline-offset-4 hover:underline ${
                          isSelected ? "text-primary" : "text-foreground"
                        }`}
                      >
                        {isSelected ? "استمارة التقديم مفتوحة" : "التقديم على الوظيفة"}
                        <span aria-hidden>←</span>
                      </a>
                    </div>
                    {isSelected ? <span className="mt-1 h-2 w-2 rounded-full bg-primary" aria-hidden /> : null}
                  </div>
                </article>
              );
            })}
          </div>
        )}
      </section>

      <section className="rounded-2xl border border-primary/25 bg-primary/[0.03] p-5 sm:p-8">
        <div className="mb-6 flex flex-wrap items-end justify-between gap-3">
          <div>
            <p className="text-xs font-semibold text-primary">استمارة التقديم</p>
            <h2 className="mt-1 text-lg font-bold">قدّم بياناتك بوضوح</h2>
          </div>
          <a
            href={`https://wa.me/${contact.whatsapp}`}
            target="_blank"
            rel="noopener noreferrer"
            className="inline-flex items-center gap-2 text-xs font-semibold text-muted-foreground hover:text-foreground"
          >
            <MessageCircle className="size-4 text-primary" />
            هل لديك سؤال قبل التقديم؟
          </a>
        </div>
        {jobs.length > 0 ? (
          <CareerApplicationForm
            jobs={jobs.map((job) => ({ id: job.id, title: job.title }))}
            selectedJobId={selected}
          />
        ) : (
          <p className="text-sm text-muted-foreground">لا توجد وظائف مفتوحة حالياً.</p>
        )}
      </section>

      <p className="flex items-center gap-2 border-t border-border pt-6 text-xs text-muted-foreground">
        <Phone className="size-3.5 text-primary" />
        للاستفسار عن الوظائف: {contact.phone}
      </p>
    </div>
  );
}
