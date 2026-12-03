import type { Metadata } from "next";
import Link from "next/link";
import { notFound } from "next/navigation";
import { ChevronLeft } from "lucide-react";
import { ProductGrid } from "@/components/shop/product-grid";
import { getCategory } from "@/modules/catalog/queries";
import { cn } from "@/lib/utils";

export const dynamic = "force-dynamic";

export async function generateMetadata({ params }: { params: Promise<{ category: string }> }): Promise<Metadata> {
  const { category } = await params;
  const row = await getCategory(category);
  if (!row) return { title: "القسم غير موجود" };
  return { title: row.nameAr, description: row.tagline ?? undefined };
}

export default async function CategoryPage({
  params,
  searchParams,
}: {
  params: Promise<{ category: string }>;
  searchParams: Promise<{ sub?: string | string[] }>;
}) {
  const [{ category }, { sub }] = await Promise.all([params, searchParams]);
  const row = await getCategory(category);
  if (!row || !row.isVisible) notFound();

  const activeSub = typeof sub === "string" ? sub : undefined;
  const products = row.subcategories
    .filter((item) => !activeSub || item.slug === activeSub)
    .flatMap((item) => item.products);

  return (
    <div className="mx-auto max-w-7xl space-y-10 px-4 py-10">
      <nav className="flex items-center gap-1 text-xs text-muted-foreground">
        <Link href="/" className="hover:underline">الرئيسية</Link>
        <ChevronLeft className="size-3.5" />
        <Link href="/shop" className="hover:underline">المتجر</Link>
        <ChevronLeft className="size-3.5" />
        <span className="text-foreground">{row.nameAr}</span>
      </nav>

      <header className="rounded-2xl bg-gradient-to-br from-secondary to-accent px-6 py-14 sm:px-10">
        <p className="text-[11px] font-semibold uppercase tracking-[0.18em] text-primary/70">قسم</p>
        <h1 className="mt-2 text-3xl font-bold leading-tight sm:text-4xl">{row.nameAr}</h1>
        {row.tagline ? <p className="mt-3 max-w-2xl text-base leading-8 text-muted-foreground">{row.tagline}</p> : null}
        <p className="mt-4 text-sm text-muted-foreground">{products.length} منتج في هذا القسم</p>
      </header>

      <div className="flex flex-wrap items-center gap-x-1 gap-y-2 rounded-xl border border-border bg-card p-4 text-sm text-muted-foreground shadow-sm">
        <Link
          href={`/shop/${row.slug}`}
          className={cn("whitespace-nowrap rounded-md px-2.5 py-1 font-medium hover:bg-secondary hover:underline underline-offset-4", !activeSub && "bg-secondary text-foreground")}
        >
          الكل
        </Link>
        {row.subcategories.map((item) => (
          <span key={item.id} className="flex items-center">
            <span aria-hidden className="mx-2.5 h-3.5 w-px bg-border" />
            <Link
              href={`/shop/${row.slug}?sub=${item.slug}`}
              className={cn("whitespace-nowrap rounded-md px-2.5 py-1 font-medium hover:bg-secondary hover:underline underline-offset-4", activeSub === item.slug && "bg-secondary text-foreground")}
            >
              {item.nameAr}
            </Link>
          </span>
        ))}
      </div>

      <p className="text-sm text-muted-foreground">{products.length} منتج</p>
      <ProductGrid products={products} />
    </div>
  );
}
