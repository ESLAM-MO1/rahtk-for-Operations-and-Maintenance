import type { Metadata } from "next";
import Link from "next/link";
import { Search } from "lucide-react";
import { Input } from "@/components/ui/input";
import { Button } from "@/components/ui/button";
import { ProductGrid } from "@/components/shop/product-grid";
import { listCategories, listProducts } from "@/modules/catalog/queries";

export const metadata: Metadata = {
  title: "المتجر",
  description: "منظفات ومطهرات راحتك: عناية شخصية، غسيل ملابس، نظافة منزلية ومؤسسية، وأسعار جملة.",
};

export const dynamic = "force-dynamic";

export default async function ShopPage({ searchParams }: { searchParams: Promise<{ q?: string | string[] }> }) {
  const { q } = await searchParams;
  const query = typeof q === "string" ? q.trim() : "";
  const [categories, products] = await Promise.all([listCategories(), listProducts({ q: query || undefined })]);

  return (
    <div className="mx-auto max-w-7xl space-y-14 px-4 py-10">
      <header className="space-y-5">
        <p className="text-[11px] font-semibold uppercase tracking-[0.18em] text-primary/70">المتجر</p>
        <h1 className="text-3xl font-bold sm:text-4xl">{query ? `نتائج البحث عن «${query}»` : "متجر راحتك"}</h1>
        <p className="max-w-2xl text-base leading-8 text-muted-foreground">
          منتجات مصنعنا مباشرة إليك بأسعار المصنع. اختر من أقسام النظافة الثمانية، وأضف الكرتون لطلب الجملة.
        </p>
        <form action="/shop" className="flex max-w-xl gap-2">
          <div className="relative flex-1">
            <Search className="pointer-events-none absolute start-3 top-1/2 size-4 -translate-y-1/2 text-muted-foreground" />
            <Input name="q" defaultValue={query} placeholder="ابحث عن منتج..." className="ps-9" />
          </div>
          <Button type="submit">بحث</Button>
        </form>
      </header>

      <nav className="flex flex-wrap items-center gap-x-1 gap-y-2 rounded-xl border border-border bg-card p-4 text-sm text-muted-foreground shadow-sm">
        {categories.map((category, index) => (
          <span key={category.id} className="flex items-center">
            {index > 0 ? <span aria-hidden className="mx-2.5 h-3.5 w-px bg-border" /> : null}
            <Link href={`/shop/${category.slug}`} className="whitespace-nowrap font-medium hover:text-primary hover:underline underline-offset-4">
              {category.nameAr}
            </Link>
          </span>
        ))}
      </nav>

      <section>
        <div className="mb-8 flex flex-wrap items-center justify-between gap-3">
          <p className="text-sm text-muted-foreground">{products.length} منتج متاح — الأسعار تشمل ضريبة القيمة المضافة</p>
        </div>
        <ProductGrid products={products} />
      </section>
    </div>
  );
}
