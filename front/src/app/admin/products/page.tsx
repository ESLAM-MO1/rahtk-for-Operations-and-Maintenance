import Link from "next/link";
import { Input } from "@/components/ui/input";
import { Button } from "@/components/ui/button";
import { adminProducts } from "@/modules/admin/queries";
import { formatSar } from "@/lib/money";

export const dynamic = "force-dynamic";

export default async function AdminProductsPage({
  searchParams,
}: {
  searchParams: Promise<{ q?: string; archived?: string; deleted?: string }>;
}) {
  const { q, archived, deleted } = await searchParams;
  const query = typeof q === "string" ? q : "";
  const products = await adminProducts(query);
  const notice = archived
    ? "تم أرشفة المنتج وإخفاؤه من الموقع والتطبيق."
    : deleted
      ? "تم حذف المنتج نهائياً."
      : "";

  return (
    <div className="space-y-5">
      {notice ? (
        <p className="rounded-lg border bg-secondary px-4 py-2 text-sm text-secondary-foreground">{notice}</p>
      ) : null}
      <div className="flex flex-wrap items-center justify-between gap-3">
        <div>
          <h1 className="text-2xl font-bold">المنتجات</h1>
          <p className="text-sm text-muted-foreground">
            {products.length} منتج {query ? `مطابق لبحث «${query}»` : "في الكتالوج"}.
          </p>
        </div>
        <div className="flex flex-wrap items-center gap-2">
          <form className="flex items-center gap-2">
            <Input name="q" defaultValue={query} placeholder="ابحث عن منتج..." className="w-64" />
            <Button type="submit" variant="outline" size="sm">بحث</Button>
            {query ? (
              <Link href="/admin/products" className="text-xs text-muted-foreground hover:text-foreground">
                مسح
              </Link>
            ) : null}
          </form>
          <Button render={<Link href="/admin/products/new" />}>منتج جديد</Button>
        </div>
      </div>

      <div className="overflow-x-auto rounded-xl border bg-card">
        <table className="w-full min-w-180 text-sm">
          <thead className="bg-muted/50 text-xs text-muted-foreground">
            <tr>
              <th className="px-4 py-2.5 text-start font-medium">المنتج</th>
              <th className="px-4 py-2.5 text-start font-medium">القسم</th>
              <th className="px-4 py-2.5 text-start font-medium">الأنواع</th>
              <th className="px-4 py-2.5 text-start font-medium">أقل سعر</th>
              <th className="px-4 py-2.5 text-start font-medium">الحالة</th>
              <th className="px-4 py-2.5 text-start font-medium" />
            </tr>
          </thead>
          <tbody>
            {products.length === 0 ? (
              <tr>
                <td colSpan={6} className="px-4 py-10 text-center text-muted-foreground">
                  لا توجد منتجات مطابقة.
                </td>
              </tr>
            ) : null}
            {products.map((product) => {
              const cheapest = product.variants.reduce(
                (min, variant) => Math.min(min, variant.retailPrice),
                Number.POSITIVE_INFINITY,
              );
              return (
                <tr key={product.id} className="border-t hover:bg-muted/30">
                  <td className="px-4 py-3">
                    <p className="font-medium">{product.nameAr}</p>
                    <p className="text-xs text-muted-foreground">{product.slug}</p>
                  </td>
                  <td className="px-4 py-3 text-muted-foreground">{product.subcategory.category.nameAr}</td>
                  <td className="px-4 py-3 text-muted-foreground">{product.variants.length}</td>
                  <td className="px-4 py-3 tabular-nums">{Number.isFinite(cheapest) ? formatSar(cheapest) : "—"}</td>
                  <td className="px-4 py-3">
                    <div className="flex flex-wrap gap-1">
                      <span className={`rounded-full px-2 py-0.5 text-xs ${product.isActive ? "bg-secondary text-secondary-foreground" : "border text-muted-foreground"}`}>
                        {product.isActive ? "نشط" : "مخفي"}
                      </span>
                      {product.wholesaleOnly ? <span className="rounded-full border px-2 py-0.5 text-xs">جملة</span> : null}
                    </div>
                  </td>
                  <td className="px-4 py-3 text-end">
                    <Link href={`/admin/products/${product.id}`} className="text-sm font-medium text-primary hover:underline">
                      تعديل
                    </Link>
                  </td>
                </tr>
              );
            })}
          </tbody>
        </table>
      </div>
    </div>
  );
}
