import type { Metadata } from "next";
import { Search } from "lucide-react";
import { Input } from "@/components/ui/input";
import { Button } from "@/components/ui/button";
import { ProductGrid } from "@/components/shop/product-grid";
import { listProducts } from "@/modules/catalog/queries";

export const metadata: Metadata = {
  title: "البحث",
};

export const dynamic = "force-dynamic";

export default async function SearchPage({ searchParams }: { searchParams: Promise<{ q?: string | string[] }> }) {
  const { q } = await searchParams;
  const query = typeof q === "string" ? q.trim() : "";
  const products = query ? await listProducts({ q: query, limit: 40 }) : [];

  return (
    <div className="mx-auto max-w-7xl space-y-10 px-4 py-10">
      <header className="space-y-3">
        <p className="text-[11px] font-semibold uppercase tracking-[0.18em] text-primary/70">البحث</p>
        <h1 className="text-3xl font-bold">البحث في المتجر</h1>
      </header>

      <form action="/search" className="flex max-w-2xl gap-2">
        <div className="relative flex-1">
          <Search className="pointer-events-none absolute start-3 top-1/2 size-4 -translate-y-1/2 text-muted-foreground" />
          <Input name="q" defaultValue={query} placeholder="ابحث عن صابون، مطهر، منظف..." className="ps-9" autoFocus />
        </div>
        <Button type="submit">بحث</Button>
      </form>

      {!query ? (
        <p className="text-sm text-muted-foreground">اكتب اسم منتج أو وصف للبحث في المتجر.</p>
      ) : (
        <section>
          <div className="mb-8">
            <h2 className="text-xl font-bold">نتائج «{query}»</h2>
            <p className="mt-1 text-sm text-muted-foreground">{products.length} منتج</p>
          </div>
          <ProductGrid products={products} />
        </section>
      )}
    </div>
  );
}
