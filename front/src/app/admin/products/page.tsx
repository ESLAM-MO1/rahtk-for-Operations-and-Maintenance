import Link from "next/link";
import { Badge } from "@/components/ui/badge";
import { Input } from "@/components/ui/input";
import { adminProducts } from "@/modules/admin/queries";
import { formatSar } from "@/lib/money";

export const dynamic = "force-dynamic";

export default async function AdminProductsPage() {
  const products = await adminProducts();

  return (
    <div className="space-y-5">
      <div className="flex flex-wrap items-center justify-between gap-3">
        <div>
          <h1 className="text-2xl font-bold">المنتجات</h1>
          <p className="text-sm text-muted-foreground">{products.length} منتج في الكتالوج.</p>
        </div>
        <Input placeholder="بحث سريع..." className="max-w-xs" disabled />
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
                      <Badge variant={product.isActive ? "secondary" : "outline"}>{product.isActive ? "نشط" : "مخفي"}</Badge>
                      {product.wholesaleOnly ? <Badge variant="outline">جملة</Badge> : null}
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
