import type { Metadata } from "next";
import { CalendarDays, GraduationCap, Layers3, Users } from "lucide-react";
import { TrainingEnrollmentForm } from "@/components/forms/training-enrollment-form";
import { publicCourses } from "@/modules/training/queries";
import { formatSar } from "@/lib/money";
import {
  TRAINING_CATEGORY_LABELS,
  TRAINING_MODE_LABELS,
  type TrainingMode,
} from "@/lib/careers-training";

export const metadata: Metadata = {
  title: "التدريب والتأهيل",
  description: "دورات راحتك التدريبية في النظافة والصيانة والسلامة وإدارة الفرق — سجّل أونلاين واطّلع على كافة تفاصيل الدورة.",
};

export const dynamic = "force-dynamic";

function dateText(value: Date | null) {
  if (!value) return "يُحدد لاحقاً";
  return new Intl.DateTimeFormat("ar-SA", { dateStyle: "medium" }).format(value);
}

export default async function TrainingPage({
  searchParams,
}: {
  searchParams: Promise<Record<string, string | string[] | undefined>>;
}) {
  const params = await searchParams;
  const requested = typeof params.course === "string" ? params.course : "";
  const courses = await publicCourses();
  const available = courses.filter((course) => course.seatsLeft > 0);
  const selected = available.some((course) => course.id === requested)
    ? requested
    : (available[0]?.id ?? "");

  return (
    <div className="mx-auto max-w-6xl space-y-12 px-4 py-10">
      <header className="max-w-3xl space-y-4">
        <p className="text-[11px] font-semibold uppercase tracking-[0.18em] text-primary/70">
          أكاديمية راحتك للتدريب
        </p>
        <h1 className="text-3xl font-bold sm:text-4xl">تدرّب على أساس العمل، لا على الورق</h1>
        <p className="text-base leading-8 text-muted-foreground">
          دورات عملية قصيرة في النظافة المؤسسية والصيانة والسلامة وإدارة الفرق. اختر الدورة المناسبة،
          وسجّل بياناتك — ويتواصل معك فريق التدريب لتأكيد الحضور والمكان.
        </p>
      </header>

      <section className="grid gap-3 sm:grid-cols-3">
        {[
          { icon: Layers3, title: "ورش عملية", text: "تطبيق مباشر على نفس المعدات والمواد المستخدمة في العمل." },
          { icon: Users, title: "مجموعات صغيرة", text: "مقاعد محدودة لضمان متابعة كل متدرب بشكل فردي." },
          { icon: GraduationCap, title: "مدربون متخصصون", text: "إشراف مهندسين ومشرفين من فريق راحتك." },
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
          <h2 className="text-xl font-bold">الدورات المتاحة ({available.length})</h2>
          <p className="text-xs text-muted-foreground">المقاعد تُحدَّث فور كل تسجيل.</p>
        </div>

        {courses.length === 0 ? (
          <p className="rounded-xl border border-dashed p-10 text-center text-sm text-muted-foreground">
            لا توجد دورات معلنة حالياً.
          </p>
        ) : (
          <div className="grid gap-4 lg:grid-cols-2">
            {courses.map((course) => {
              const full = course.seatsLeft <= 0;
              const isSelected = !full && course.id === selected;
              return (
                <article
                  key={course.id}
                  className={`flex flex-col rounded-2xl border p-5 shadow-sm transition-colors ${
                    isSelected ? "border-primary bg-primary/5" : "border-border bg-card"
                  } ${full ? "opacity-70" : ""}`}
                >
                  <div className="flex flex-wrap items-start justify-between gap-2">
                    <h3 className="text-lg font-bold">{course.title}</h3>
                    <span className="rounded-full bg-secondary px-3 py-1 text-[11px] font-semibold text-primary">
                      {TRAINING_CATEGORY_LABELS[course.category] ?? course.category}
                    </span>
                  </div>

                  <p className="mt-3 text-sm leading-7 text-muted-foreground">{course.description}</p>

                  <div className="mt-4 grid gap-2 text-xs text-muted-foreground sm:grid-cols-2">
                    <span className="inline-flex items-center gap-1.5">
                      <CalendarDays className="size-3.5" /> {dateText(course.startDate)}
                    </span>
                    <span className="inline-flex items-center gap-1.5">
                      <GraduationCap className="size-3.5" /> {course.duration} ·{" "}
                      {TRAINING_MODE_LABELS[course.mode as TrainingMode] ?? course.mode}
                    </span>
                    <span className="inline-flex items-center gap-1.5">
                      <Users className="size-3.5" /> {course.seatsLeft} مقعد متبقٍ من {course.seats}
                    </span>
                    <span className="inline-flex items-center gap-1.5">{course.venue || course.city}</span>
                  </div>

                  <div className="mt-4 flex flex-wrap items-center justify-between gap-3 border-t border-border pt-4">
                    <p className="text-sm font-bold text-primary">
                      {course.price > 0 ? formatSar(course.price) : "مجاني"}
                    </p>
                    {full ? (
                      <span className="rounded-lg bg-secondary px-4 py-2 text-xs font-semibold text-muted-foreground">
                        اكتملت المقاعد
                      </span>
                    ) : (
                      <a
                        href={`/training?course=${encodeURIComponent(course.id)}#enroll`}
                        className={`inline-flex items-center rounded-lg px-5 py-2.5 text-sm font-semibold transition-colors ${
                          isSelected
                            ? "bg-primary text-primary-foreground hover:bg-primary/90"
                            : "border border-border bg-background hover:bg-secondary/60"
                        }`}
                      >
                        {isSelected ? "المطلوب تعبئة الاستمارة" : "سجّل الآن"}
                      </a>
                    )}
                  </div>
                </article>
              );
            })}
          </div>
        )}
      </section>

      {available.length > 0 ? (
        <section id="enroll" className="scroll-mt-24 rounded-2xl border border-border bg-card p-5 shadow-sm sm:p-8">
          <div className="mb-6 flex items-center gap-2">
            <GraduationCap className="size-5 text-primary" strokeWidth={1.8} />
            <h2 className="text-lg font-bold">استمارة التسجيل</h2>
          </div>
          <TrainingEnrollmentForm
            courses={available.map((course) => ({ id: course.id, title: course.title }))}
            selectedCourseId={selected}
          />
        </section>
      ) : null}
    </div>
  );
}
