import Link from "next/link";
import { ArrowRight } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Textarea } from "@/components/ui/textarea";
import { Field } from "@/components/forms/field";
import { adminSubcategories } from "@/modules/admin/queries";
import { createProductAction } from "@/modules/admin/actions";
import { SCENTS, SCENT_LABELS, SIZES, SIZE_LABELS } from "@/lib/options";

export const dynamic = "force-dynamic";

const errors: Record<string, string> = {
  missing: "أكمل الحقول المطلوبة: القسم، الاسم، الرابط، الحجم والسعر.",
  slug: "الرابط (slug) مستخدم بالفعل لمنتج آخر.",
};

export default async function AdminNewProductPage({
  searchParams,
}: {
  searchParams: Promise<{ error?: string }>;
}) {
  const [{ error }, subcategories] = await Promise.all([searchParams, adminSubcategories()]);

  return (
    <div className="space-y-5">
      <div>
        <Link href="/admin/products" className="inline-flex items-center gap-1 text-xs text-muted-foreground hover:text-foreground">
          <ArrowRight className="size-3.5" />
          كل المنتجات
        </Link>
        <h1 className="mt-1 text-2xl font-bold">منتج جديد</h1>
        <p className="text-sm text-muted-foreground">
          يُنشأ المنتج مع نوعه الأول. يمكنك إضافة بقية الأنواع والصور من صفحة التعديل.
        </p>
      </div>

      {error ? (
        <p className="rounded-lg border border-destructive/40 bg-destructive/10 px-4 py-2 text-sm text-destructive">
          {errors[error] ?? "تعذّر إنشاء المنتج."}
        </p>
      ) : null}

      <form action={createProductAction} className="space-y-4 rounded-xl border bg-card p-5">
        <Field label="القسم الفرعي" htmlFor="subcategoryId">
          <select
            id="subcategoryId"
            name="subcategoryId"
            required
            className="h-10 w-full rounded-md border border-input bg-background px-3 text-sm"
          >
            <option value="">اختر القسم</option>
            {subcategories.map((item) => (
              <option key={item.id} value={item.id}>
                {item.category.nameAr} / {item.nameAr}
              </option>
            ))}
          </select>
        </Field>

        <div className="grid gap-4 sm:grid-cols-2">
          <Field label="اسم المنتج" htmlFor="nameAr">
            <Input id="nameAr" name="nameAr" required />
          </Field>
          <Field label="الرابط (slug)" htmlFor="slug" hint="أحرف إنجليزية صغيرة وأرقام وشرطات">
            <Input id="slug" name="slug" required dir="ltr" placeholder="soap-liquid-oud" />
          </Field>
        </div>

        <Field label="وصف قصير" htmlFor="shortDesc">
          <Input id="shortDesc" name="shortDesc" />
        </Field>
        <Field label="الوصف الكامل" htmlFor="description">
          <Textarea id="description" name="description" rows={3} />
        </Field>

        <div className="flex flex-wrap gap-5 border-t pt-4">
          <label className="inline-flex items-center gap-2 text-sm">
            <input type="checkbox" name="isActive" defaultChecked className="size-4 accent-primary" />
            منتج نشط
          </label>
          <label className="inline-flex items-center gap-2 text-sm">
            <input type="checkbox" name="wholesaleOnly" className="size-4 accent-primary" />
            للجملة فقط
          </label>
        </div>

        <div className="space-y-3 border-t pt-4">
          <h2 className="text-sm font-semibold">النوع الأول</h2>
          <div className="grid gap-4 sm:grid-cols-3">
            <Field label="الحجم" htmlFor="size">
              <select id="size" name="size" required className="h-10 w-full rounded-md border border-input bg-background px-3 text-sm">
                {SIZES.map((size) => (
                  <option key={size} value={size}>
                    {SIZE_LABELS[size]}
                  </option>
                ))}
              </select>
            </Field>
            <Field label="الرائحة" htmlFor="scent">
              <select id="scent" name="scent" className="h-10 w-full rounded-md border border-input bg-background px-3 text-sm">
                <option value="none">بدون رائحة</option>
                {SCENTS.filter((scent) => scent !== "unscented").map((scent) => (
                  <option key={scent} value={scent}>
                    {SCENT_LABELS[scent]}
                  </option>
                ))}
              </select>
            </Field>
            <Field label="المخزون" htmlFor="stock">
              <Input id="stock" name="stock" defaultValue="0" inputMode="numeric" />
            </Field>
            <Field label="سعر المفرد (ر.س)" htmlFor="retailPrice">
              <Input id="retailPrice" name="retailPrice" inputMode="decimal" required />
            </Field>
            <Field label="سعر الجملة (ر.س)" htmlFor="wholesalePrice" hint="اختياري">
              <Input id="wholesalePrice" name="wholesalePrice" inputMode="decimal" />
            </Field>
          </div>
        </div>

        <Button type="submit">إنشاء المنتج</Button>
      </form>
    </div>
  );
}
