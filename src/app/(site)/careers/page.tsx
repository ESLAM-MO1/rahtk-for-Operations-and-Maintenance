import type { Metadata } from "next";
import { BriefcaseBusiness, MapPin, Sparkles, Wallet } from "lucide-react";
import { CareerApplicationForm } from "@/components/forms/career-application-form";
import { publicJobs } from "@/modules/careers/queries";
import { JOB_EMPLOYMENT_LABELS } from "@/lib/careers-training";

export const metadata: Metadata = {
  title: "الوظائف والتوظيف",
  description: "انضم إلى فريق راحتك للتشغيل والصيانة — تصفح الوظائف المتاحة وقدّم سيرتك الذاتية.",
};

export const dynamic = "force-dynamic";

export default async function CareersPage({
  searchParams,
}: {
  searchParams: Promise<Record<string, string | string[] | undefined>>;
}) {
  const params = await searchParams;
  const requested = typeof params.job === "string" ? params.job : "";
  const jobs = await publicJobs();
  const selected = jobs.some((job) => job.id === requested) ? requested : (jobs[0]?.id ?? "");

  return (
    <div className="mx-auto max-w-6xl space-y-12 px-4 py-10">
      <header className="max-w-3xl space-y-4">
        <p className="text-[11px] font-semibold uppercase tracking-[0.18em] text-primary/70">
          فرص عمل في راحتك
        </p>
        <h1 className="text-3xl font-bold sm:text-4xl">ابنِ معنا فريقاً يريح الناس</h1>
        <p className="text-base leading-8 text-muted-foreground">
          نعمل في التشغيل والصيانة والنظافة المؤسسية، ونبحث عن أشخاص يحبون الإتقان والعمل الجماعي.
          اختر الوظيفة المناسبة، قدّم سيرتك الذاتية، وسيتواصل معك فريقنا مباشرة.
        </p>
      </header>

      <section className="grid gap-3 sm:grid-cols-3">
        {[
          { icon: BriefcaseBusiness, title: "وظائف حقيقية", text: "فرص مُحدَّثة في التشغيل والصيانة والخدمة." },
          { icon: Wallet, title: "راتب واضح", text: "نطاق الراتب معلن مع كل وظيفة قبل التقديم." },
          { icon: Sparkles, title: "نمو مستمر", text: "تدريب عملي وإشراف مباشر من بداية العمل." },
        ].map((item) => (
          <div key={item.title} className="rounded-xl border border-border bg-card p-5 shadow-sm">
            <span className="grid size-9 place-items-center rounded-full bg-primary/10 text-primary">
              <item.icon className="size-4.5" strokeWidth={1.8} />
            </span>
            <p className="mt-3 text-sm font-semibold">{item.title}</p>
            <p className="mt-1 text-xs leading-6 text-muted-foreground">{item.text}</p>
          </div>
        ))}
      </section>

      <section className="space-y-4">
        <div className="flex flex-wrap items-end justify-between gap-2">
          <h2 className="text-xl font-bold">الوظائف المتاحة ({jobs.length})</h2>
          <p className="text-xs text-muted-foreground">اضغط «قدّم الآن» لتعبئة الاستمارة مباشرة.</p>
        </div>

        {jobs.length === 0 ? (
          <p className="rounded-xl border border-dashed p-10 text-center text-sm text-muted-foreground">
            لا توجد وظائف متاحة حالياً. يمكنك متابعة الصفحة لاحقاً.
          </p>
        ) : (
          <div className="grid gap-4 lg:grid-cols-2">
            {jobs.map((job) => {
              const isSelected = job.id === selected;
              return (
                <article
                  key={job.id}
                  className={`flex flex-col rounded-2xl border p-5 shadow-sm transition-colors ${
                    isSelected ? "border-primary bg-primary/5" : "border-border bg-card"
                  }`}
                >
                  <div className="flex flex-wrap items-start justify-between gap-3">
                    <div>
                      <h3 className="text-lg font-bold">{job.title}</h3>
                      <p className="mt-1 text-xs text-muted-foreground">{job.department}</p>
                    </div>
                    <span className="rounded-full bg-secondary px-3 py-1 text-[11px] font-semibold text-primary">
                      {(JOB_EMPLOYMENT_LABELS[job.employmentType as keyof typeof JOB_EMPLOYMENT_LABELS] ?? job.employmentType)}
                    </span>
                  </div>

                  <div className="mt-3 flex flex-wrap gap-x-4 gap-y-1.5 text-xs text-muted-foreground">
                    <span className="inline-flex items-center gap-1">
                      <MapPin className="size-3.5" /> {job.city}
                    </span>
                    {job.salaryRange ? (
                      <span className="inline-flex items-center gap-1">
                        <Wallet className="size-3.5" /> {job.salaryRange}
                      </span>
                    ) : null}
                  </div>

                  <p className="mt-3 text-sm leading-7 text-muted-foreground">{job.description}</p>
                  <p className="mt-3 text-xs leading-6 text-muted-foreground">
                    <span className="font-semibold text-foreground">المتطلبات: </span>
                    {job.requirements}
                  </p>

                  <a
                    href={`/careers?job=${encodeURIComponent(job.id)}#apply`}
                    className={`mt-5 inline-flex w-fit items-center rounded-lg px-5 py-2.5 text-sm font-semibold transition-colors ${
                      isSelected
                        ? "bg-primary text-primary-foreground hover:bg-primary/90"
                        : "border border-border bg-background hover:bg-secondary/60"
                    }`}
                  >
                    {isSelected ? "المطلوب تعبئة الاستمارة" : "قدّم الآن"}
                  </a>
                </article>
              );
            })}
          </div>
        )}
      </section>

      {jobs.length > 0 ? (
        <section id="apply" className="scroll-mt-24 rounded-2xl border border-border bg-card p-5 shadow-sm sm:p-8">
          <div className="mb-6 flex items-center gap-2">
            <Sparkles className="size-5 text-primary" strokeWidth={1.8} />
            <h2 className="text-lg font-bold">استمارة التقديم</h2>
          </div>
          <CareerApplicationForm jobs={jobs.map((job) => ({ id: job.id, title: job.title }))} selectedJobId={selected} />
        </section>
      ) : null}
    </div>
  );
}
