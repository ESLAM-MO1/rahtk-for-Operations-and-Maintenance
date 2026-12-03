import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { selectClass } from "@/components/forms/field";
import { adminUsers } from "@/modules/admin/queries";
import { resetUserPasswordAction, updateUserRoleAction } from "@/modules/admin/actions";

export const dynamic = "force-dynamic";

const roleLabels: Record<string, string> = {
  customer: "عميل",
  staff: "موظف",
  admin: "مدير",
};

export default async function AdminCustomersPage() {
  const users = await adminUsers();

  return (
    <div className="space-y-8">
      <div>
        <h1 className="text-2xl font-bold">الحسابات</h1>
        <p className="text-sm text-muted-foreground">
          كل حسابات الموقع: العملاء والمنشآت والموظفون. تقدر تغيّر الصلاحية أو تعيد تعيين كلمة المرور لأي حساب.
        </p>
      </div>

      {users.length === 0 ? (
        <p className="rounded-xl border border-dashed p-6 text-sm text-muted-foreground">
          لا توجد حسابات بعد — تُنشأ من صفحة «حسابي» عبر التسجيل.
        </p>
      ) : (
        <div className="space-y-3">
          {users.map((user) => (
            <div key={user.id} className="rounded-xl border bg-card p-4">
              <div className="flex flex-wrap items-start justify-between gap-3">
                <div>
                  <p className="font-semibold">
                    {user.name} <span className="text-xs font-normal tabular-nums text-muted-foreground">{user.phone}</span>
                  </p>
                  <p className="mt-0.5 text-xs text-muted-foreground">
                    {new Intl.DateTimeFormat("ar-SA", { dateStyle: "medium" }).format(user.createdAt)} ·{" "}
                    {user._count.orders} طلب · {user._count.subscriptions} اشتراك
                    {user.company ? ` · منشأة: ${user.company.name}` : ""}
                  </p>
                </div>
                <Badge variant={user.role === "customer" ? "outline" : "default"}>
                  {roleLabels[user.role] ?? user.role}
                </Badge>
              </div>

              <div className="mt-3 flex flex-wrap items-end gap-4 border-t pt-3">
                <form action={updateUserRoleAction} className="flex items-center gap-2">
                  <input type="hidden" name="id" value={user.id} />
                  <select name="role" defaultValue={user.role} className={selectClass + " h-9 w-32"}>
                    {Object.entries(roleLabels).map(([value, label]) => (
                      <option key={value} value={value}>{label}</option>
                    ))}
                  </select>
                  <Button type="submit" size="sm" variant="outline">تغيير الصلاحية</Button>
                </form>

                <form action={resetUserPasswordAction} className="flex items-center gap-2">
                  <input type="hidden" name="id" value={user.id} />
                  <Input name="password" type="password" placeholder="كلمة مرور جديدة" className="h-9 w-44" minLength={6} required />
                  <Button type="submit" size="sm" variant="outline">تعيين كلمة المرور</Button>
                </form>
              </div>
            </div>
          ))}
        </div>
      )}
    </div>
  );
}
