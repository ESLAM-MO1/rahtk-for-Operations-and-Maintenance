import type { Metadata } from "next";
import Link from "next/link";
import { ArrowLeft, Check, Building2 } from "lucide-react";
import { Button } from "@/components/ui/button";
import { ServiceForm } from "@/components/forms/service-form";
import { servicePages } from "@/modules/services/content";

export const metadata: Metadata = {
  title: "التشغيل والصيانة",
  description: "خدمات عمالة النظافة والصيانة العامة والتنظيف العميق للمدارس والشركات والمساجد والفنادق في الرياض.",
};

export default function ServicesPage() {
  return (
    <div className="mx-auto max-w-7xl space-y-20 px-4 py-10">
      <section className="relative overflow-hidden rounded-2xl bg-gradient-to-br from-secondary to-accent px-6 py-16 sm:px-10 sm:py-20">
        {/* eslint-disable-next-line @next/next/no-img-element */}
        <img
          src="/brand/services-banner.webp"
          alt=""
          aria-hidden
          width={1493}
          height={640}
          loading="eager"
          className="absolute inset-0 size-full object-cover object-center opacity-70"
        />
        <div className="absolute inset-0 bg-gradient-to-l from-background via-background/80 to-transparent" />
        <div className="relative max-w-2xl">
          <p className="text-[11px] font-semibold uppercase tracking-[0.18em] text-primary/70">فريق داخلي، ليس وسيطاً</p>
          <h1 className="mt-4 text-3xl font-bold leading-tight sm:text-4xl lg:text-5xl">
            تشغيل وصيانة تريح بالك
          </h1>
          <p className="mt-5 text-base leading-8 text-muted-foreground">
            عمال نظافة وصيانة بعقود واضحة، ومشرف واحد مسؤول عن منشأتك. نغطي الرياض والمنطقة الوسطى، ونخدم المدارس
            والمساجد والفنادق والشركات.
          </p>
          <div className="mt-8 flex flex-wrap gap-3">
            <Button size="lg" render={<a href="#request" />}>
              احجز خدمة
              <ArrowLeft className="size-4" />
            </Button>
            <Button size="lg" variant="outline" render={<Link href="/quote" />}>
              اطلب عرض سعر
            </Button>
          </div>
        </div>
      </section>

      <section>
        <div className="grid gap-8 md:grid-cols-3">
          {servicePages.map((service) => (
            <article key={service.slug} className="flex flex-col items-center rounded-xl border border-border bg-card p-8 text-center shadow-sm">
              <service.icon className="size-10 text-primary" strokeWidth={1.4} />
              <h2 className="mt-5 text-lg font-bold">{service.title}</h2>
              <p className="mt-1 text-xs font-semibold text-muted-foreground">{service.tagline}</p>
              <p className="mt-4 flex-1 text-sm leading-7 text-muted-foreground">{service.intro}</p>
              <Link
                href={`/services/${service.slug}`}
                className="mt-5 inline-flex items-center gap-1 rounded-md border border-border px-4 py-2 text-sm font-medium text-primary transition-colors hover:bg-secondary"
              >
                تفاصيل الخدمة
              </Link>
            </article>
          ))}
        </div>
      </section>

      <section className="grid gap-10 rounded-2xl border border-border bg-secondary/40 p-6 lg:grid-cols-[1fr_1.2fr] lg:p-10">
        <div className="space-y-6">
          <h2 className="text-2xl font-bold sm:text-3xl">كيف نبدأ؟</h2>
          <ol className="space-y-5">
            {[
              { title: "معاينة مجانية", text: "نزور المكان ونحدد الاحتياج والمساحات." },
              { title: "عرض سعر مكتوب", text: "تفصيل العمالة والمواد والمدة والسعر." },
              { title: "بدء التشغيل", text: "فريق ومشرف وخطة عمل واضحة." },
              { title: "متابعة شهرية", text: "تقرير واجتماع مراجعة مع المسؤول." },
            ].map((step) => (
              <li key={step.title} className="flex gap-3">
                <Check className="mt-0.5 size-5 shrink-0 text-primary" />
                <div>
                  <p className="font-semibold">{step.title}</p>
                  <p className="text-sm text-muted-foreground">{step.text}</p>
                </div>
              </li>
            ))}
          </ol>
        </div>

        <div id="request" className="rounded-xl border border-border bg-card p-6 shadow-sm">
          <h2 className="mb-1 text-lg font-bold">اطلب خدمة</h2>
          <p className="mb-5 text-sm text-muted-foreground">عبّي البيانات وبنتواصل معك لتأكيد المعاينة.</p>
          <ServiceForm />
        </div>
      </section>

      <section className="rounded-2xl bg-primary px-6 py-12 text-center text-primary-foreground sm:px-12">
        <h2 className="text-2xl font-bold sm:text-3xl">قطاعات نخدمها</h2>
        <div className="mt-6 flex flex-wrap items-center justify-center gap-3">
          {["مدارس", "مستشفيات", "مساجد", "فنادق", "مطاعم", "شركات", "منازل"].map((item) => (
            <span key={item} className="rounded-full border border-white/20 bg-white/10 px-4 py-1.5 text-sm">
              {item}
            </span>
          ))}
        </div>
        <Button
          size="lg"
          variant="secondary"
          className="mt-8"
          render={<Link href="/quote" />}
        >
          <Building2 className="size-4" />
          اطلب عرض سعر لمنشأتك
        </Button>
      </section>
    </div>
  );
}
