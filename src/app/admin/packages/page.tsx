import { Input } from "@/components/ui/input";
import { Textarea } from "@/components/ui/textarea";
import { Button } from "@/components/ui/button";
import { selectClass } from "@/components/forms/field";
import { adminPackageItemOptions, adminPackages } from "@/modules/admin/queries";
import { addPackageItemAction, deletePackageItemAction, updatePackageAction } from "@/modules/admin/actions";
import { SCENT_LABELS, SIZE_LABELS, type Scent, type Size } from "@/lib/options";

export const dynamic = "force-dynamic";

function variantLabel(size: string, scent: string | null) {
  const sizeLabel = SIZE_LABELS[size as Size] ?? size;
  const scentLabel = scent ? ` — ${SCENT_LABELS[scent as Scent] ?? scent}` : "";
  return `${sizeLabel}${scentLabel}`;
}

export default async function AdminPackagesPage() {
  const [packages, options] = await Promise.all([adminPackages(), adminPackageItemOptions()]);

  return (
    <div className="space-y-5">
      <div>
        <h1 className="text-2xl font-bold">الباقات</h1>
        <p className="text-sm text-muted-foreground">تحكم في أسعار الباقات ومحتواها المعروض.</p>
      </div>

      <div className="grid gap-4">
        {packages.map((item) => (
          <div key={item.id} className="space-y-4 rounded-xl border bg-card p-5">
            <form action={updatePackageAction} className="space-y-3">
              <input type="hidden" name="id" value={item.id} />
              <div className="grid gap-3 sm:grid-cols-[1fr_auto]">
                <div className="space-y-1.5">
                  <label className="text-xs text-muted-foreground" htmlFor={`name-${item.id}`}>اسم الباقة</label>
                  <Input id={`name-${item.id}`} name="nameAr" defaultValue={item.nameAr} required />
                </div>
                <label className="inline-flex items-center gap-2 self-end pb-2 text-sm">
                  <input type="checkbox" name="isActive" defaultChecked={item.isActive} className="size-4 accent-primary" />
                  نشطة
                </label>
              </div>
              <div className="space-y-1.5">
                <label className="text-xs text-muted-foreground" htmlFor={`desc-${item.id}`}>الوصف</label>
                <Textarea id={`desc-${item.id}`} name="description" rows={2} defaultValue={item.description ?? ""} />
              </div>
              <div className="grid gap-3 sm:grid-cols-3">
                <div className="space-y-1.5">
                  <label className="text-xs text-muted-foreground" htmlFor={`price-${item.id}`}>السعر (ر.س)</label>
                  <Input id={`price-${item.id}`} name="price" defaultValue={(item.price / 100).toFixed(2)} inputMode="decimal" required />
                </div>
                <div className="space-y-1.5">
                  <label className="text-xs text-muted-foreground" htmlFor={`compare-${item.id}`}>السعر قبل الخصم</label>
                  <Input id={`compare-${item.id}`} name="comparePrice" defaultValue={item.comparePrice ? (item.comparePrice / 100).toFixed(2) : ""} inputMode="decimal" />
                </div>
                <div className="space-y-1.5">
                  <label className="text-xs text-muted-foreground" htmlFor={`sub-${item.id}`}>سعر الاشتراك الشهري</label>
                  <Input id={`sub-${item.id}`} name="subscriptionPrice" defaultValue={item.subscriptionPrice ? (item.subscriptionPrice / 100).toFixed(2) : ""} inputMode="decimal" />
                </div>
              </div>
              <Button type="submit" variant="outline">حفظ الباقة</Button>
            </form>

            <div className="space-y-3 border-t pt-4">
              <p className="text-sm font-medium">محتويات الباقة ({item.items.length})</p>
              {item.items.length > 0 ? (
                <ul className="divide-y border">
                  {item.items.map((entry) => (
                    <li key={entry.id} className="flex items-center justify-between gap-3 px-3 py-2 text-sm">
                      <span>
                        {entry.product.nameAr}
                        <span className="text-muted-foreground">
                          {" "}— {entry.variant ? variantLabel(entry.variant.size, entry.variant.scent) : "بدون نوع"}
                        </span>
                      </span>
                      <span className="flex items-center gap-3">
                        <span className="tabular-nums text-muted-foreground">×{entry.qty}</span>
                        <form action={deletePackageItemAction}>
                          <input type="hidden" name="id" value={entry.id} />
                          <Button type="submit" variant="ghost" size="sm" className="text-destructive">حذف</Button>
                        </form>
                      </span>
                    </li>
                  ))}
                </ul>
              ) : (
                <p className="border border-dashed p-3 text-sm text-muted-foreground">
                  لا توجد محتويات — أضف المنتجات التي تشملها الباقة.
                </p>
              )}

              <form action={addPackageItemAction} className="flex flex-wrap items-center gap-2">
                <input type="hidden" name="packageId" value={item.id} />
                <select name="variantId" required className={selectClass + " h-9 w-72"} defaultValue="">
                  <option value="" disabled>اختر منتجاً ونوعه</option>
                  {options.map((product) => (
                    <optgroup key={product.id} label={product.nameAr}>
                      {product.variants.map((variant) => (
                        <option key={variant.id} value={variant.id}>
                          {variantLabel(variant.size, variant.scent)}
                        </option>
                      ))}
                    </optgroup>
                  ))}
                </select>
                <Input name="qty" type="number" min={1} max={100} defaultValue={1} className="w-20" aria-label="الكمية" />
                <Button type="submit" size="sm">أضف للمحتويات</Button>
              </form>
            </div>
          </div>
        ))}
      </div>
    </div>
  );
}
