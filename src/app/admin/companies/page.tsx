import { Button } from "@/components/ui/button";
import { Badge } from "@/components/ui/badge";
import { selectClass } from "@/components/forms/field";
import { adminCompanies } from "@/modules/admin/queries";
import { updateCompanyAction } from "@/modules/admin/actions";
import { PLACE_LABELS, type PLACE_TYPES } from "@/lib/options";

export const dynamic = "force-dynamic";

type PlaceKey = (typeof PLACE_TYPES)[number];

const statusLabels: Record<string, string> = {
  pending: "بانتظار الاعتماد",
  approved: "معتمد",
  rejected: "مرفوض",
};

const tierLabels: Record<string, string> = {
  standard: "قياسي",
  tier1: "شريحة 1",
  tier2: "شريحة 2",
};

export default async function AdminCompaniesPage() {
  const companies = await adminCompanies();

  return (
    <div className="space-y-8">
      <div>
        <h1 className="text-2xl font-bold">حسابات المنشآت</h1>
        <p className="text-sm text-muted-foreground">
          اعتمد حسابات الجملة وحدد شريحة السعر لكل منشأة. الاعتماد يفعّل أسعار الجملة على طلباتها.
        </p>
      </div>

      {companies.length === 0 ? (
        <p className="rounded-xl border border-dashed p-6 text-sm text-muted-foreground">
          لا توجد حسابات منشآت بعد — تسجل المنشآت من صفحة إنشاء الحساب مع تعبئة بيانات الشركة.
        </p>
      ) : (
        <div className="space-y-3">
          {companies.map((company) => (
            <div key={company.id} className="rounded-xl border bg-card p-4">
              <div className="flex flex-wrap items-start justify-between gap-3">
                <div>
                  <p className="font-semibold">
                    {company.name}{" "}
                    <span className="text-xs font-normal text-muted-foreground">
                      {PLACE_LABELS[company.type as PlaceKey] ?? company.type}
                    </span>
                  </p>
                  <p className="text-xs text-muted-foreground">
                    {company.users.map((user) => `${user.name} (${user.phone})`).join("، ") || "بدون مستخدمين"}
                    {company.taxNumber ? ` · ض.ر ${company.taxNumber}` : ""} · {company._count.orders} طلب
                  </p>
                </div>
                <Badge variant={company.status === "approved" ? "default" : "outline"}>
                  {statusLabels[company.status] ?? company.status}
                </Badge>
              </div>

              <form action={updateCompanyAction} className="mt-3 flex flex-wrap items-center gap-2 border-t pt-3">
                <input type="hidden" name="id" value={company.id} />
                <select name="status" defaultValue={company.status} className={selectClass + " h-9 w-40"}>
                  {Object.entries(statusLabels).map(([value, label]) => (
                    <option key={value} value={value}>{label}</option>
                  ))}
                </select>
                <select name="priceTier" defaultValue={company.priceTier} className={selectClass + " h-9 w-32"}>
                  {Object.entries(tierLabels).map(([value, label]) => (
                    <option key={value} value={value}>{label}</option>
                  ))}
                </select>
                <Button type="submit" size="sm" variant="outline">حفظ</Button>
              </form>
            </div>
          ))}
        </div>
      )}
    </div>
  );
}
