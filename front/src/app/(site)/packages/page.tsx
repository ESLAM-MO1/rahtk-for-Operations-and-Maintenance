import type { Metadata } from "next";
import Link from "next/link";
import { Button } from "@/components/ui/button";
import { PackageCard } from "@/components/shop/package-card";
import { listPackages } from "@/modules/content/queries";

export const metadata: Metadata = {
  title: "الباقات الجاهزة",
  description: "باقات راحتك الجاهزة للبيت والمدرسة والمسجد والفندق والسيارة، بأسعار أوفر وتوصيل لبابك.",
};

export const dynamic = "force-dynamic";

export default async function PackagesPage() {
  const packages = await listPackages();

  return (
    <div className="mx-auto max-w-7xl space-y-16 px-4 py-10">
      <header className="rounded-2xl bg-gradient-to-br from-secondary to-accent px-6 py-16 sm:px-10 sm:py-20">
        <p className="text-[11px] font-semibold uppercase tracking-[0.18em] text-primary/70">الباقات الجاهزة</p>
        <h1 className="mt-4 text-3xl font-bold leading-tight sm:text-4xl lg:text-5xl">باقات راحتك الجاهزة</h1>
        <p className="mt-5 max-w-2xl text-base leading-8 text-muted-foreground">
          اخترنا لك المنتجات التي تحتاجها فعلاً في باقة واحدة بسعر أقل من شرائها مفردة. مناسبة للبيت والمدرسة والمسجد
          والفندق والسيارة.
        </p>
      </header>

      <div className="grid gap-5 sm:grid-cols-2 lg:grid-cols-3">
        {packages.map((item) => (
          <PackageCard
            key={item.id}
            item={{
              slug: item.slug,
              nameAr: item.nameAr,
              description: item.description,
              audience: item.audience,
              price: item.price,
              comparePrice: item.comparePrice,
              subscriptionPrice: item.subscriptionPrice,
              items: item.items.map((entry) => ({ productName: entry.product.nameAr, qty: entry.qty })),
            }}
          />
        ))}
      </div>

      <section className="rounded-2xl border border-border bg-secondary/40 px-6 py-14 text-center sm:px-12">
        <div className="mx-auto max-w-3xl">
          <h2 className="text-2xl font-bold sm:text-3xl">تحتاج باقة مخصصة؟</h2>
          <p className="mt-3 text-base leading-8 text-muted-foreground">
            نبني لك باقة على مقاس منشأتك: عدد الموظفين، المساحات، ومعدل الاستهلاك الشهري. توصيل مجاني فوق 300 ر.س،
            وفاتورة ضريبية معتمدة.
          </p>
          <div className="mt-6 flex flex-wrap justify-center gap-3">
            <Button size="lg" render={<Link href="/quote" />}>اطلب عرض سعر</Button>
            <Button size="lg" variant="outline" render={<Link href="/contact" />}>تواصل معنا</Button>
          </div>
        </div>
      </section>
    </div>
  );
}
