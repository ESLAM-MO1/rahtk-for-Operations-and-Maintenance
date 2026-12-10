import Link from "next/link";
import { notFound } from "next/navigation";
import { ArrowDown, ArrowRight, ArrowUp, CheckCircle2, Trash2, Upload } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Textarea } from "@/components/ui/textarea";
import { Field } from "@/components/forms/field";
import { adminProduct } from "@/modules/admin/queries";
import {
  archiveProductAction,
  createVariantAction,
  deleteProductAction,
  deleteProductImageAction,
  moveProductImageAction,
  updateProductAction,
  updateVariantAction,
  uploadProductImageAction,
} from "@/modules/admin/actions";
import { SCENTS, SCENT_LABELS, SIZES, SIZE_LABELS, type Scent, type Size } from "@/lib/options";

export const dynamic = "force-dynamic";

export default async function AdminProductEditPage({
  params,
  searchParams,
}: {
  params: Promise<{ id: string }>;
  searchParams: Promise<{ saved?: string; error?: string }>;
}) {
  const [{ id }, { saved, error }] = await Promise.all([params, searchParams]);
  const product = await adminProduct(id);
  if (!product) notFound();

  return (
    <div className="space-y-5">
      <div className="flex flex-wrap items-center justify-between gap-3">
        <div>
          <Link href="/admin/products" className="inline-flex items-center gap-1 text-xs text-muted-foreground hover:text-foreground">
            <ArrowRight className="size-3.5" />
            كل المنتجات
          </Link>
          <h1 className="mt-1 text-2xl font-bold">{product.nameAr}</h1>
          <p className="text-sm text-muted-foreground">
            {product.subcategory.category.nameAr} / {product.subcategory.nameAr}
          </p>
        </div>
        {saved ? (
          <span className="inline-flex items-center gap-1.5 rounded-lg bg-secondary px-3 py-1.5 text-sm text-secondary-foreground">
            <CheckCircle2 className="size-4" />
            تم الحفظ
          </span>
        ) : null}
      </div>

      <form action={updateProductAction} className="space-y-4 rounded-xl border bg-card p-5">
        <input type="hidden" name="id" value={product.id} />
        <input type="hidden" name="slug" value={product.slug} />

        <Field label="اسم المنتج" htmlFor="nameAr">
          <Input id="nameAr" name="nameAr" defaultValue={product.nameAr} required />
        </Field>
        <Field label="وصف قصير" htmlFor="shortDesc">
          <Input id="shortDesc" name="shortDesc" defaultValue={product.shortDesc ?? ""} />
        </Field>
        <Field label="الوصف الكامل" htmlFor="description">
          <Textarea id="description" name="description" rows={4} defaultValue={product.description ?? ""} />
        </Field>
        <div className="grid gap-4 sm:grid-cols-2">
          <Field label="طريقة الاستخدام" htmlFor="usage">
            <Textarea id="usage" name="usage" rows={3} defaultValue={product.usage ?? ""} />
          </Field>
          <Field label="المكونات" htmlFor="ingredients">
            <Textarea id="ingredients" name="ingredients" rows={3} defaultValue={product.ingredients ?? ""} />
          </Field>
        </div>
        <div className="flex flex-wrap gap-5 border-t pt-4">
          <label className="inline-flex items-center gap-2 text-sm">
            <input type="checkbox" name="isActive" defaultChecked={product.isActive} className="size-4 accent-primary" />
            منتج نشط
          </label>
          <label className="inline-flex items-center gap-2 text-sm">
            <input type="checkbox" name="wholesaleOnly" defaultChecked={product.wholesaleOnly} className="size-4 accent-primary" />
            للجملة فقط
          </label>
        </div>
        <Button type="submit">حفظ المنتج</Button>
      </form>

      <section className="space-y-3 rounded-xl border border-destructive/30 bg-destructive/5 p-5">
        <h2 className="text-sm font-semibold text-destructive">أرشفة أو حذف</h2>
        <p className="text-xs text-muted-foreground">
          الأرشفة تخفي المنتج من الموقع والتطبيق مع الاحتفاظ بطلباته السابقة. الحذف نهائي ولا يعمل إذا كان المنتج مستخدماً في طلب أو عرض سعر أو باقة.
        </p>
        {error === "inUse" ? (
          <p className="rounded-lg border border-destructive/40 bg-destructive/10 px-4 py-2 text-sm text-destructive">
            المنتج مرتبط بطلبات أو عروض سعر أو باقات، فاستخدم الأرشفة بدل الحذف.
          </p>
        ) : null}
        <div className="flex flex-wrap gap-2">
          <form action={archiveProductAction}>
            <input type="hidden" name="id" value={product.id} />
            <input type="hidden" name="slug" value={product.slug} />
            <Button type="submit" variant="outline">
              أرشفة المنتج
            </Button>
          </form>
          <form action={deleteProductAction}>
            <input type="hidden" name="id" value={product.id} />
            <input type="hidden" name="slug" value={product.slug} />
            <Button type="submit" variant="destructive">
              حذف نهائي
            </Button>
          </form>
        </div>
      </section>

      <section className="space-y-3">
        <h2 className="text-lg font-semibold">الأنواع والأسعار والمخزون</h2>
        <div className="overflow-x-auto rounded-xl border bg-card">
          <table className="w-full min-w-200 text-sm">
            <thead className="bg-muted/50 text-xs text-muted-foreground">
              <tr>
                <th className="px-3 py-2.5 text-start font-medium">الحجم</th>
                <th className="px-3 py-2.5 text-start font-medium">الرائحة</th>
                <th className="px-3 py-2.5 text-start font-medium">SKU</th>
                <th className="px-3 py-2.5 text-start font-medium">سعر المفرد (ر.س)</th>
                <th className="px-3 py-2.5 text-start font-medium">سعر الجملة (ر.س)</th>
                <th className="px-3 py-2.5 text-start font-medium">المخزون</th>
                <th className="px-3 py-2.5 text-start font-medium" />
              </tr>
            </thead>
            <tbody>
              {product.variants.map((variant) => (
                <tr key={variant.id} className="border-t">
                  <td className="px-3 py-2">{SIZE_LABELS[variant.size as Size] ?? variant.size}</td>
                  <td className="px-3 py-2 text-muted-foreground">
                    {variant.scent ? SCENT_LABELS[variant.scent as Scent] ?? variant.scent : "بدون رائحة"}
                  </td>
                  <td className="px-3 py-2 text-xs text-muted-foreground">{variant.sku}</td>
                  <td className="px-3 py-2 font-mono text-xs text-muted-foreground" colSpan={4}>
                    <form action={updateVariantAction} className="flex flex-wrap items-center gap-2">
                      <input type="hidden" name="id" value={variant.id} />
                      <input type="hidden" name="productId" value={product.id} />
                      <Input name="retailPrice" defaultValue={(variant.retailPrice / 100).toFixed(2)} className="h-9 w-24" inputMode="decimal" />
                      <Input
                        name="wholesalePrice"
                        defaultValue={variant.wholesalePrice ? (variant.wholesalePrice / 100).toFixed(2) : ""}
                        className="h-9 w-24"
                        inputMode="decimal"
                        placeholder="—"
                      />
                      <Input name="stock" defaultValue={variant.stock} className="h-9 w-20" inputMode="numeric" />
                      <Button type="submit" size="sm" variant="outline">حفظ</Button>
                    </form>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
        <p className="text-xs text-muted-foreground">الأسعار تُدخل بالريال وتُحفظ بالهللة. اترك سعر الجملة فارغاً لإخفائه.</p>

        <form action={createVariantAction} className="flex flex-wrap items-end gap-3 rounded-xl border border-dashed bg-card p-4">
          <input type="hidden" name="productId" value={product.id} />
          <Field label="الحجم" htmlFor="new-size">
            <select id="new-size" name="size" className="h-10 rounded-md border border-input bg-background px-3 text-sm">
              {SIZES.map((size) => (
                <option key={size} value={size}>
                  {SIZE_LABELS[size]}
                </option>
              ))}
            </select>
          </Field>
          <Field label="الرائحة" htmlFor="new-scent">
            <select id="new-scent" name="scent" className="h-10 rounded-md border border-input bg-background px-3 text-sm">
              <option value="none">بدون رائحة</option>
              {SCENTS.filter((scent) => scent !== "unscented").map((scent) => (
                <option key={scent} value={scent}>
                  {SCENT_LABELS[scent]}
                </option>
              ))}
            </select>
          </Field>
          <Field label="سعر المفرد (ر.س)" htmlFor="new-retail">
            <Input id="new-retail" name="retailPrice" inputMode="decimal" className="h-9 w-24" required />
          </Field>
          <Field label="سعر الجملة (ر.س)" htmlFor="new-wholesale">
            <Input id="new-wholesale" name="wholesalePrice" inputMode="decimal" className="h-9 w-24" />
          </Field>
          <Field label="المخزون" htmlFor="new-stock">
            <Input id="new-stock" name="stock" defaultValue="0" inputMode="numeric" className="h-9 w-20" />
          </Field>
          <Button type="submit" variant="outline">إضافة نوع</Button>
        </form>
      </section>

      <section className="space-y-3">
        <h2 className="text-lg font-semibold">صور المنتج</h2>
        <form action={uploadProductImageAction} className="flex flex-wrap items-end gap-3 border bg-card p-4">
          <input type="hidden" name="productId" value={product.id} />
          <input type="hidden" name="slug" value={product.slug} />
          <Field label="اختر صورة" htmlFor="file" hint="JPG أو PNG أو WEBP، حتى 5 ميجابايت">
            <Input id="file" name="file" type="file" accept="image/jpeg,image/png,image/webp" required className="w-64" />
          </Field>
          <Field label="وصف الصورة (بديل نصي)" htmlFor="alt" hint="اختياري">
            <Input id="alt" name="alt" className="w-56" />
          </Field>
          <Button type="submit">
            <Upload className="size-4" />
            رفع الصورة
          </Button>
        </form>

        {product.images.length > 0 ? (
          <div className="grid grid-cols-2 gap-4 sm:grid-cols-4 lg:grid-cols-6">
            {product.images.map((image, index) => (
              <figure key={image.id} className="border bg-card">
                <div className="aspect-square bg-secondary">
                  {/* eslint-disable-next-line @next/next/no-img-element */}
                  <img src={image.url} alt={image.alt ?? product.nameAr} className="size-full object-cover" />
                </div>
                <figcaption className="flex items-center justify-between gap-1 p-2">
                  <span className="text-[10px] text-muted-foreground">{index === 0 ? "الرئيسية" : `#${index + 1}`}</span>
                  <span className="flex gap-1">
                    <form action={moveProductImageAction}>
                      <input type="hidden" name="id" value={image.id} />
                      <input type="hidden" name="productId" value={product.id} />
                      <input type="hidden" name="slug" value={product.slug} />
                      <input type="hidden" name="direction" value="up" />
                      <Button type="submit" variant="ghost" size="icon" className="size-6" disabled={index === 0} aria-label="تحريك لأعلى">
                        <ArrowUp className="size-3" />
                      </Button>
                    </form>
                    <form action={moveProductImageAction}>
                      <input type="hidden" name="id" value={image.id} />
                      <input type="hidden" name="productId" value={product.id} />
                      <input type="hidden" name="slug" value={product.slug} />
                      <input type="hidden" name="direction" value="down" />
                      <Button
                        type="submit"
                        variant="ghost"
                        size="icon"
                        className="size-6"
                        disabled={index === product.images.length - 1}
                        aria-label="تحريك لأسفل"
                      >
                        <ArrowDown className="size-3" />
                      </Button>
                    </form>
                    <form action={deleteProductImageAction}>
                      <input type="hidden" name="id" value={image.id} />
                      <input type="hidden" name="productId" value={product.id} />
                      <input type="hidden" name="slug" value={product.slug} />
                      <Button type="submit" variant="ghost" size="icon" className="size-6 text-destructive" aria-label="حذف الصورة">
                        <Trash2 className="size-3" />
                      </Button>
                    </form>
                  </span>
                </figcaption>
              </figure>
            ))}
          </div>
        ) : (
          <p className="border border-dashed p-6 text-center text-sm text-muted-foreground">
            لا توجد صور بعد — تظهر للعميل مربع رمادي حتى ترفع الأولى.
          </p>
        )}
      </section>
    </div>
  );
}
