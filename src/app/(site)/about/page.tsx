import Link from "next/link";
import { ArrowLeft, FlaskConical, Factory, Users } from "lucide-react";
import { Button } from "@/components/ui/button";

export const metadata = {
  title: "من نحن",
  description: "راحتك للتشغيل والصيانة: مصنع منظفات سعودي وشركة تشغيل وصيانة في الرياض.",
};

export default function AboutPage() {
  return (
    <div className="mx-auto max-w-7xl space-y-20 px-4 py-10">
      <section className="relative overflow-hidden rounded-2xl bg-gradient-to-br from-secondary to-accent px-6 py-16 sm:px-10 sm:py-20">
        {/* eslint-disable-next-line @next/next/no-img-element */}
        <img
          src="/brand/factory-banner.webp"
          alt=""
          aria-hidden
          width={1493}
          height={640}
          loading="eager"
          className="absolute inset-0 size-full object-cover object-center opacity-70"
        />
        <div className="absolute inset-0 bg-gradient-to-l from-background via-background/80 to-transparent" />
        <div className="relative max-w-2xl">
          <p className="text-[11px] font-semibold uppercase tracking-[0.18em] text-primary/70">من نحن</p>
          <h1 className="mt-4 text-3xl font-bold leading-tight sm:text-4xl lg:text-5xl">
            مصنع ينتج النظافة، وفريق يهتم بالتفاصيل
          </h1>
          <p className="mt-5 text-base leading-8 text-muted-foreground">
            بدأت راحتك من حاجة بسيطة: منتجات نظافة بجودة ثابتة وسعر عادل، تخدم البيت والمنشأة بنفس الاهتمام. اليوم
            نجمع بين مصنع منظفات في الرياض وفريق تشغيل وصيانة يخدم المدارس والمساجد والفنادق والشركات.
          </p>
          <div className="mt-8 flex flex-wrap gap-3">
            <Button size="lg" render={<Link href="/shop" />}>تسوق منتجاتنا</Button>
            <Button size="lg" variant="outline" render={<Link href="/services" />}>خدمات التشغيل</Button>
          </div>
        </div>
      </section>

      <section>
        <div className="grid gap-8 text-center md:grid-cols-3">
          {[
            {
              icon: FlaskConical,
              title: "تصنيع المنظفات",
              text: "صابون ومطهرات ومنظفات منزلية وصناعية بتركيبات ثابتة ومواد خام مطابقة.",
            },
            {
              icon: Users,
              title: "التشغيل والصيانة",
              text: "عمالة نظافة وصيانة عامة بعقود واضحة ومشرف مسؤول وتقارير زيارة.",
            },
            {
              icon: Factory,
              title: "توريد الجملة",
              text: "باقات وأسعار كرتون للمدارس والمساجد والفنادق، وفاتورة ضريبية معتمدة.",
            },
          ].map((item) => (
            <div key={item.title} className="rounded-xl border border-border bg-card p-8 shadow-sm">
              <item.icon className="mx-auto size-8 text-primary" strokeWidth={1.4} />
              <h2 className="mt-4 text-lg font-bold">{item.title}</h2>
              <p className="mt-2 text-sm leading-7 text-muted-foreground">{item.text}</p>
            </div>
          ))}
        </div>
      </section>

      <section className="mx-auto max-w-3xl border-t pt-14 text-center">
        <h2 className="text-2xl font-bold sm:text-3xl">قيمنا في العمل</h2>
        <p className="mt-4 text-base leading-8 text-muted-foreground">
          نؤمن أن النظافة ليست منتجاً فقط، بل انضباط في المواعيد ووضوح في السعر واهتمام بالتفاصيل الصغيرة: نفس
          التركيبة في كل دفعة، ومواد مسؤولة على الأسطح، وسعر المصنع بدون وسطاء، وفريق واحد يبيعك ويخدمك.
        </p>
      </section>

      <section className="rounded-2xl border border-border bg-secondary/40 py-14 text-center">
        <div className="mx-auto flex max-w-3xl flex-col items-center gap-4">
          <h2 className="text-2xl font-bold sm:text-3xl">نبني شراكة طويلة، لا طلب واحد</h2>
          <p className="text-base text-muted-foreground">اطلب عرض سعر لمنشأتك أو جرّب باقة جاهزة للبيت.</p>
          <div className="mt-3 flex flex-wrap justify-center gap-3">
            <Button size="lg" render={<Link href="/quote" />}>عرض سعر</Button>
            <Button size="lg" variant="outline" render={<Link href="/packages" />}>الباقات</Button>
          </div>
        </div>
      </section>
    </div>
  );
}
