import type { Metadata } from "next";
import Link from "next/link";
import { notFound } from "next/navigation";
import { Check, ChevronLeft } from "lucide-react";
import { Button } from "@/components/ui/button";
import { ServiceForm } from "@/components/forms/service-form";
import { findService, servicePages } from "@/modules/services/content";

export function generateStaticParams() {
  return servicePages.map((service) => ({ kind: service.slug }));
}

export async function generateMetadata({ params }: { params: Promise<{ kind: string }> }): Promise<Metadata> {
  const { kind } = await params;
  const service = findService(kind);
  if (!service) return { title: "الخدمة غير موجودة" };
  return { title: service.title, description: service.intro };
}

export default async function ServiceDetailPage({ params }: { params: Promise<{ kind: string }> }) {
  const { kind } = await params;
  const service = findService(kind);
  if (!service) notFound();

  return (
    <div className="mx-auto max-w-7xl space-y-16 px-4 py-10">
      <nav className="flex items-center gap-1 text-xs text-muted-foreground">
        <Link href="/" className="hover:underline">الرئيسية</Link>
        <ChevronLeft className="size-3.5" />
        <Link href="/services" className="hover:underline">التشغيل والصيانة</Link>
        <ChevronLeft className="size-3.5" />
        <span className="text-foreground">{service.title}</span>
      </nav>

      <section className="rounded-2xl bg-gradient-to-br from-secondary to-accent px-6 py-14 sm:px-10">
        <div className="max-w-2xl">
          <p className="text-[11px] font-semibold uppercase tracking-[0.18em] text-primary/70">خدمة</p>
          <h1 className="mt-4 text-3xl font-bold leading-tight sm:text-4xl">{service.title}</h1>
          <p className="mt-2 text-sm font-semibold text-muted-foreground">{service.tagline}</p>
          <p className="mt-5 text-base leading-8 text-muted-foreground">{service.intro}</p>
          <div className="mt-7 flex flex-wrap gap-3">
            <Button size="lg" render={<a href="#request" />}>احجز الخدمة</Button>
            <Button size="lg" variant="outline" render={<Link href="/quote" />}>عرض سعر</Button>
          </div>
        </div>
      </section>

      <section className="grid gap-10 lg:grid-cols-[1fr_1.1fr]">
        <div className="space-y-6">
          <div className="rounded-xl border border-border bg-card p-6 shadow-sm">
            <h2 className="text-lg font-bold">ماذا تشمل الخدمة؟</h2>
            <ul className="mt-4 space-y-3 text-sm">
              {service.bullets.map((item) => (
                <li key={item} className="flex items-start gap-2.5">
                  <Check className="mt-0.5 size-4 shrink-0 text-primary" />
                  {item}
                </li>
              ))}
            </ul>
          </div>
          <div>
            <h2 className="text-lg font-bold">لمن تصلح؟</h2>
            <div className="mt-3 flex flex-wrap items-center gap-x-1 gap-y-2 text-sm text-muted-foreground">
              {service.sectors.map((item, index) => (
                <span key={item} className="flex items-center">
                  {index > 0 ? <span aria-hidden className="mx-2.5 h-3.5 w-px bg-border" /> : null}
                  {item}
                </span>
              ))}
            </div>
          </div>
          <p className="max-w-xl text-sm leading-8 text-muted-foreground">
            الخدمة تُقدَّر بعد معاينة المكان. نحدد عدد العمال أو الفنيين والمدة والمواد، ثم نرسل عرض سعر مكتوب قبل
            البدء، ويمكن دمجها مع توريد منظفات من مصنعنا بسعر جملة.
          </p>
        </div>

        <div id="request" className="rounded-xl border border-border bg-card p-6 shadow-sm sm:p-8">
          <h2 className="mb-1 text-lg font-bold">طلب الخدمة</h2>
          <p className="mb-5 text-sm text-muted-foreground">اترك بياناتك وموعدك المفضل.</p>
          <ServiceForm defaultKind={service.slug} />
        </div>
      </section>

      <section className="border-t pt-10">
        <h2 className="mb-6 text-lg font-bold">خدمات أخرى</h2>
        <div className="grid gap-4 sm:grid-cols-2">
          {servicePages.filter((item) => item.slug !== service.slug).map((item) => (
            <Link
              key={item.slug}
              href={`/services/${item.slug}`}
              className="group flex items-start gap-4 rounded-xl border border-border bg-card p-5 shadow-sm transition-colors hover:border-primary/40"
            >
              <item.icon className="mt-0.5 size-6 text-primary" strokeWidth={1.4} />
              <span>
                <span className="block text-sm font-bold group-hover:text-primary">{item.title}</span>
                <span className="block text-xs text-muted-foreground">{item.tagline}</span>
              </span>
            </Link>
          ))}
        </div>
      </section>
    </div>
  );
}
