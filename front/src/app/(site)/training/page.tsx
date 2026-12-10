import type { Metadata } from "next";
import { CalendarDays, MapPin } from "lucide-react";
import { TrainingEnrollmentForm } from "@/components/forms/training-enrollment-form";
import { publicCourses } from "@/modules/training/queries";
import { getContactInfo } from "@/modules/content/queries";
import { formatSar } from "@/lib/money";
import {
  TRAINING_CATEGORY_LABELS,
  TRAINING_MODE_LABELS,
  type TrainingMode,
} from "@/lib/careers-training";

export const metadata: Metadata = {
  title: "التدريب والتأهيل",
  description: "دورات راحتك العملية في النظافة والصيانة والسلامة وإدارة الفرق — سجّل وتعرّف على التفاصيل قبل الحضور.",
};

export const dynamic = "force-dynamic";

function dateText(value: Date | null) {
  if (!value) return "سيُحدَّد الموعد بعد التسجيل";
  return new Intl.DateTimeFormat("ar-SA", { dateStyle: "medium" }).format(value);
}

const flow = [
  {
    title: "ما الذي ستعرفه قبل البدء",
    text: "نوضّح لك في بداية الدورة مهامها والأدوات المستخدمة ومدتها بالساعات.",
  },
  {
    title: "تطبيق عملي",
    text: "الشرح موجز، والتطبيق هو الأساس. تتدرب على المواد والمعدات نفسها المستخدمة في مواقع العمل لدينا.",
  },
  {
    title: "نتيجة واضحة",
    text: "في النهاية ستتمكن من قراءة الموقع، والتمييز بين الأعمال اليومية والتنظيف العميق، وطرح ما تحتاج معرفته.",
  },
];

export default async function TrainingPage({
  searchParams,
}: {
  searchParams: Promise<Record<string, string | string[] | undefined>>;
}) {
  const params = await searchParams;
  const requested = typeof params.course === "string" ? params.course : "";
  const contact = await getContactInfo();
  const courses = await publicCourses();
  const available = courses.filter((course) => course.seatsLeft > 0);
  const selected = available.some((course) => course.id === requested)
    ? requested
    : (available[0]?.id ?? "");

  return (
    <div className="mx-auto max-w-5xl space-y-12 px-4 py-10">
      <header className="max-w-3xl space-y-4">
        <p className="text-xs font-semibold text-primary">تدريب راحتك</p>
        <h1 className="text-3xl font-bold leading-tight sm:text-4xl">تعلّم العمل من ممارسيه</h1>
        <p className="text-base leading-8 text-muted-foreground">
          دورات قصيرة عملية في النظافة والصيانة والسلامة وإدارة الفرق. تكون التكلفة والمكان وعدد المقاعد واضحة
          قبل التسجيل. ولأي استفسار، تواصل معنا عبر الأرقام في نهاية الصفحة.
        </p>
      </header>

      <section className="border-y border-border py-6">
        <h2 className="mb-5 text-sm font-bold">ماذا تتضمن الدورة؟</h2>
        <div className="grid gap-0 md:grid-cols-3">
          {flow.map((item, index) => (
            <div key={item.title} className="border-border py-4 md:px-6 md:first:ps-0 md:last:pe-0 md:[&:not(:first-child)]:border-s">
              <p className="text-xs font-bold tabular-nums text-primary">0{index + 1}</p>
              <p className="mt-2 text-sm font-semibold">{item.title}</p>
              <p className="mt-1.5 text-sm leading-7 text-muted-foreground">{item.text}</p>
            </div>
          ))}
        </div>
      </section>

      <section className="space-y-4">
        <div className="flex flex-wrap items-end justify-between gap-2">
          <h2 className="text-xl font-bold">الدورات المعروضة ({courses.length})</h2>
          <p className="text-xs text-muted-foreground">يُحدَّث عدد المقاعد بعد كل تسجيل.</p>
        </div>

        {courses.length === 0 ? (
          <p className="rounded-xl border border-dashed p-10 text-center text-sm text-muted-foreground">
            لا توجد دورات معروضة حالياً.
          </p>
        ) : (
          <div className="overflow-hidden rounded-xl border border-border bg-card">
            {courses.map((course, index) => {
              const full = course.seatsLeft <= 0;
              const isSelected = !full && course.id === selected;
              return (
                <article
                  key={course.id}
                  className={`border-b border-border last:border-b-0 ${isSelected ? "bg-primary/5" : ""} ${full ? "opacity-60" : ""}`}
                >
                  <div className="flex flex-wrap items-start gap-4 p-5 sm:p-6">
                    <span className="mt-0.5 text-xs font-bold tabular-nums text-muted-foreground">
                      {String(index + 1).padStart(2, "0")}
                    </span>
                    <div className="min-w-0 flex-1">
                      <div className="flex flex-wrap items-center gap-x-3 gap-y-1">
                        <h3 className="text-lg font-bold">{course.title}</h3>
                        <span className="text-xs text-muted-foreground">
                          {TRAINING_CATEGORY_LABELS[course.category] ?? course.category}
                        </span>
                      </div>
                      <p className="mt-2 text-xs text-muted-foreground">
                        {course.duration} · {TRAINING_MODE_LABELS[course.mode as TrainingMode] ?? course.mode} ·{" "}
                        {course.seatsLeft} مقعد متبقٍ من {course.seats}
                      </p>
                      <p className="mt-3 text-sm leading-7 text-muted-foreground">{course.description}</p>
                      <div className="mt-3 flex flex-wrap gap-x-5 gap-y-1 text-xs text-muted-foreground">
                        <span className="inline-flex items-center gap-1.5">
                          <CalendarDays className="size-3.5" /> {dateText(course.startDate)}
                        </span>
                        <span className="inline-flex items-center gap-1.5">
                          <MapPin className="size-3.5" /> {course.venue || course.city}
                        </span>
                        <span className="font-semibold text-primary">
                          {course.price > 0 ? formatSar(course.price) : "مجانية"}
                        </span>
                      </div>
                      {full ? (
                        <p className="mt-4 text-sm font-semibold text-muted-foreground">
                          اكتملت مقاعد الدورة — تابع الدورة القادمة
                        </p>
                      ) : (
                        <a
                          href={`/training?course=${encodeURIComponent(course.id)}#enroll`}
                          className={`mt-4 inline-flex items-center gap-1 text-sm font-semibold underline-offset-4 hover:underline ${
                            isSelected ? "text-primary" : "text-foreground"
                          }`}
                        >
                          {isSelected ? "استمارة التسجيل مفتوحة" : "التسجيل في الدورة"}
                          <span aria-hidden>←</span>
                        </a>
                      )}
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
        <div className="mb-6">
          <p className="text-xs font-semibold text-primary">استمارة التسجيل</p>
          <h2 className="mt-1 text-lg font-bold">أدخل بياناتك، وسنتواصل معك لتأكيد الحضور</h2>
        </div>
        {available.length > 0 ? (
          <TrainingEnrollmentForm
            courses={available.map((course) => ({ id: course.id, title: course.title }))}
            selectedCourseId={selected}
          />
        ) : (
          <p className="text-sm text-muted-foreground">لا توجد دورات مفتوحة للتسجيل حالياً.</p>
        )}
      </section>

      <p className="border-t border-border pt-6 text-xs text-muted-foreground">
        للاستفسار عن الدورات أو التدريب داخل المنشآت: {contact.phone}
      </p>
    </div>
  );
}
