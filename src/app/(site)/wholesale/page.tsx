import type { Metadata } from "next";
import Link from "next/link";
import { Button } from "@/components/ui/button";
import { listWholesaleProducts } from "@/modules/catalog/queries";
import { formatSar } from "@/lib/money";
import { SIZE_LABELS, type Size } from "@/lib/options";

export const metadata: Metadata = {
  title: "عروض الجملة",
  description: "أسعار جملة بالكرتون للمدارس والمساجد والفنادق والشركات من مصنع راحتك.",
};

export const dynamic = "force-dynamic";

export default async function WholesalePage() {
  const products = await listWholesaleProducts();

  const rows = products
    .map((product) => {
      const variant = product.variants.find((item) => item.wholesalePrice);
      if (!variant?.wholesalePrice) return null;
      return {
        id: product.id,
        nameAr: product.nameAr,
        category: product.subcategory.category.nameAr,
        size: SIZE_LABELS[variant.size as Size] ?? variant.size,
        retail: variant.retailPrice,
        wholesale: variant.wholesalePrice,
      };
    })
    .filter((row): row is NonNullable<typeof row> => row !== null);

  return (
    <div className="mx-auto max-w-7xl space-y-14 px-4 py-10">
      <header className="rounded-2xl bg-gradient-to-br from-secondary to-accent px-6 py-16 sm:px-10 sm:py-20">
        <p className="text-[11px] font-semibold uppercase tracking-[0.18em] text-primary/70">عروض الجملة</p>
        <h1 className="mt-4 text-3xl font-bold leading-tight sm:text-4xl lg:text-5xl">أسعار جملة من المصنع مباشرة</h1>
        <p className="mt-5 max-w-3xl text-base leading-8 text-muted-foreground">
          للمدارس والمساجد والفنادق والمطاعم والشركات: أسعار كرتون مخفضة، فاتورة ضريبية، وتوصيل مجدول حسب استهلاكك.
          الحد الأدنى 10 كراتين في الطلب.
        </p>
        <div className="mt-8 flex flex-wrap gap-3">
          <Button size="lg" render={<Link href="/quote" />}>اطلب عرض سعر</Button>
          <Button size="lg" variant="outline" render={<Link href="/account" />}>سجل حساب شركة</Button>
        </div>
      </header>

      <section className="rounded-2xl border border-border bg-card p-6 shadow-sm sm:p-8">
        <div className="mb-6 flex flex-wrap items-end justify-between gap-3">
          <h2 className="text-xl font-bold">قائمة أسعار الجملة</h2>
          <span className="text-xs text-muted-foreground">{rows.length} منتج — أسعار تقديرية تُثبت في عرض السعر الرسمي</span>
        </div>

        <div className="overflow-x-auto">
          <table className="w-full border-collapse text-sm">
            <thead>
              <tr className="border-b bg-secondary">
                <th className="px-3 py-3 text-start font-bold">المنتج</th>
                <th className="px-3 py-3 text-start font-bold">القسم</th>
                <th className="px-3 py-3 text-start font-bold">الحجم</th>
                <th className="px-3 py-3 text-start font-bold">سعر المفرد</th>
                <th className="px-3 py-3 text-start font-bold">سعر الجملة</th>
              </tr>
            </thead>
            <tbody>
              {rows.map((row) => (
                <tr key={row.id} className="border-b last:border-0 hover:bg-secondary/40">
                  <td className="px-3 py-3 font-medium">{row.nameAr}</td>
                  <td className="px-3 py-3 text-muted-foreground">{row.category}</td>
                  <td className="px-3 py-3 text-muted-foreground">{row.size}</td>
                  <td className="px-3 py-3 tabular-nums text-muted-foreground">{formatSar(row.retail)}</td>
                  <td className="px-3 py-3 tabular-nums font-semibold text-primary">{formatSar(row.wholesale)}</td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </section>

      <section>
        <div className="grid gap-8 text-center md:grid-cols-3">
          {[
            { title: "1. سجل حسابك", text: "أنشئ حساباً وأضف بيانات المنشأة والرقم الضريبي." },
            { title: "2. اعتماد الحساب", text: "نراجع البيانات ونحدد شريحة السعر المناسبة." },
            { title: "3. اطلب كرتون", text: "تصلك الأسعار الخاصة وتطلب مباشرة أو بعرض سعر." },
          ].map((step) => (
            <div key={step.title} className="rounded-xl border border-border bg-card p-6 shadow-sm">
              <p className="text-lg font-bold">{step.title}</p>
              <p className="mt-2 text-sm leading-7 text-muted-foreground">{step.text}</p>
            </div>
          ))}
        </div>
      </section>
    </div>
  );
}
