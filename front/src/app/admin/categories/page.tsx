import { Input } from "@/components/ui/input";
import { Button } from "@/components/ui/button";
import { adminCategories } from "@/modules/admin/queries";
import { updateCategoryAction } from "@/modules/admin/actions";

export const dynamic = "force-dynamic";

export default async function AdminCategoriesPage() {
  const categories = await adminCategories();

  return (
    <div className="space-y-5">
      <div>
        <h1 className="text-2xl font-bold">الأقسام</h1>
        <p className="text-sm text-muted-foreground">عدّل أسماء الأقسام ووصفها وإظهارها في المتجر.</p>
      </div>

      <div className="grid gap-3">
        {categories.map((category) => (
          <form key={category.id} action={updateCategoryAction} className="grid items-end gap-3 rounded-xl border bg-card p-4 sm:grid-cols-[1fr_1.5fr_auto_auto]">
            <input type="hidden" name="id" value={category.id} />
            <div className="space-y-1.5">
              <label className="text-xs text-muted-foreground" htmlFor={`name-${category.id}`}>الاسم</label>
              <Input id={`name-${category.id}`} name="nameAr" defaultValue={category.nameAr} required />
            </div>
            <div className="space-y-1.5">
              <label className="text-xs text-muted-foreground" htmlFor={`tagline-${category.id}`}>الوصف</label>
              <Input id={`tagline-${category.id}`} name="tagline" defaultValue={category.tagline ?? ""} />
            </div>
            <label className="inline-flex items-center gap-2 pb-2 text-sm">
              <input type="checkbox" name="isVisible" defaultChecked={category.isVisible} className="size-4 accent-primary" />
              ظاهر
            </label>
            <Button type="submit" variant="outline">حفظ</Button>
          </form>
        ))}
      </div>
    </div>
  );
}
