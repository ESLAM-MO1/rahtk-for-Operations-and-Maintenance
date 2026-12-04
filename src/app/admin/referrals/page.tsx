import { Button } from "@/components/ui/button";
import { Badge } from "@/components/ui/badge";
import { selectClass } from "@/components/forms/field";
import { adminReferrals, referralSummary } from "@/modules/referrals/queries";
import { updateReferralStatusAction } from "@/modules/referrals/actions";
import {
  REFERRAL_AREAS,
  REFERRAL_HOUSING_TYPES,
  REFERRAL_SERVICES,
  REFERRAL_STATUSES,
  REFERRAL_STATUS_LABELS,
  type ReferralStatus,
} from "@/lib/labels";
import { Phone, UserRound } from "lucide-react";
import { formatNationalAddress } from "@/lib/national-address";

export const dynamic = "force-dynamic";

function date(value: Date) {
  return new Intl.DateTimeFormat("ar-SA", { dateStyle: "medium", timeStyle: "short" }).format(value);
}

export default async function AdminReferralsPage({
  searchParams,
}: {
  searchParams: Promise<Record<string, string | string[] | undefined>>;
}) {
  const params = await searchParams;
  const pick = (key: string) => (typeof params[key] === "string" ? (params[key] as string) : "");

  const filters = {
    area: pick("area"),
    housingType: pick("housingType"),
    service: pick("service"),
    status: pick("status"),
  };

  const [referrals, summary] = await Promise.all([adminReferrals(filters), referralSummary()]);

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-bold">ترشيحات العملاء</h1>
        <p className="text-sm text-muted-foreground">
          كل عميل ترشّحه عميل من معارفه — اتصل به وحوّله إلى عقد عند التعاقد.
        </p>
      </div>

      {/* ── الملخص ─────────────────────────────────────────────── */}
      <div className="grid gap-3 sm:grid-cols-3 lg:grid-cols-6">
        <div className="rounded-xl border border-border bg-card p-4">
          <p className="text-xs text-muted-foreground">إجمالي الترشيحات</p>
          <p className="mt-1 text-2xl font-bold tabular-nums">{summary.total}</p>
        </div>
        {REFERRAL_STATUSES.map((status) => (
          <div key={status} className="rounded-xl border border-border bg-card p-4">
            <p className="text-xs text-muted-foreground">{REFERRAL_STATUS_LABELS[status]}</p>
            <p className="mt-1 text-2xl font-bold tabular-nums">{summary.byStatus[status] ?? 0}</p>
          </div>
        ))}
      </div>

      {/* ── الفلاتر ────────────────────────────────────────────── */}
      <form method="get" className="grid gap-3 rounded-xl border border-border bg-card p-4 sm:grid-cols-2 lg:grid-cols-5">
        <div>
          <label className="mb-1 block text-xs font-medium text-muted-foreground" htmlFor="filter-area">
            المنطقة
          </label>
          <select id="filter-area" name="area" defaultValue={filters.area} className={selectClass + " h-9 text-xs"}>
            <option value="">كل المناطق</option>
            {REFERRAL_AREAS.map((area) => (
              <option key={area} value={area}>
                {area}
              </option>
            ))}
          </select>
        </div>
        <div>
          <label className="mb-1 block text-xs font-medium text-muted-foreground" htmlFor="filter-housing">
            نوع السكن
          </label>
          <select
            id="filter-housing"
            name="housingType"
            defaultValue={filters.housingType}
            className={selectClass + " h-9 text-xs"}
          >
            <option value="">كل الأنواع</option>
            {REFERRAL_HOUSING_TYPES.map((type) => (
              <option key={type} value={type}>
                {type}
              </option>
            ))}
          </select>
        </div>
        <div>
          <label className="mb-1 block text-xs font-medium text-muted-foreground" htmlFor="filter-service">
            نوع الخدمة
          </label>
          <select
            id="filter-service"
            name="service"
            defaultValue={filters.service}
            className={selectClass + " h-9 text-xs"}
          >
            <option value="">كل الخدمات</option>
            {REFERRAL_SERVICES.map((service) => (
              <option key={service} value={service}>
                {service}
              </option>
            ))}
          </select>
        </div>
        <div>
          <label className="mb-1 block text-xs font-medium text-muted-foreground" htmlFor="filter-status">
            الحالة
          </label>
          <select
            id="filter-status"
            name="status"
            defaultValue={filters.status}
            className={selectClass + " h-9 text-xs"}
          >
            <option value="">كل الحالات</option>
            {REFERRAL_STATUSES.map((status) => (
              <option key={status} value={status}>
                {REFERRAL_STATUS_LABELS[status]}
              </option>
            ))}
          </select>
        </div>
        <div className="flex items-end gap-2">
          <Button type="submit" size="sm" variant="outline">
            تصفية
          </Button>
          <Button type="reset" size="sm" variant="ghost" render={<a href="/admin/referrals" />}>
            مسح
          </Button>
        </div>
      </form>

      {/* ── القائمة ────────────────────────────────────────────── */}
      {referrals.length === 0 ? (
        <p className="rounded-xl border border-dashed p-8 text-center text-sm text-muted-foreground">
          لا توجد ترشيحات مطابقة.
        </p>
      ) : (
        <div className="space-y-3">
          {referrals.map((referral) => (
            <div key={referral.id} className="rounded-xl border border-border bg-card p-4">
              <div className="flex flex-wrap items-start justify-between gap-3">
                <div>
                  <p className="font-semibold">
                    {referral.clientName}{" "}
                    <span className="text-xs font-normal text-muted-foreground" dir="ltr">
                      {referral.number}
                    </span>
                  </p>
                  <p className="text-xs text-muted-foreground">
                    {referral.shortAddress || referral.street
                      ? formatNationalAddress({
                          city: referral.area,
                          district: referral.district,
                          street: referral.street ?? "",
                          buildingNumber: referral.buildingNumber ?? "",
                          postalCode: referral.postalCode ?? "",
                          additionalNumber: referral.additionalNumber ?? "",
                          shortAddress: referral.shortAddress ?? "",
                        })
                      : `${referral.area} — ${referral.district}`} · {referral.housingType}
                    {referral.workplace ? ` · ${referral.workplace}` : ""}
                    {referral.familySize ? ` · ${referral.familySize} أفراد` : ""}
                  </p>
                  <p className="mt-1 text-xs text-muted-foreground">
                    <span className="inline-flex items-center gap-1">
                      <UserRound className="size-3" />
                      ترشيه: {referral.referrerName} ({referral.referrerPhone})
                    </span>
                  </p>
                  {referral.services.length > 0 ? (
                    <div className="mt-2 flex flex-wrap gap-1.5">
                      {referral.services.map((service) => (
                        <span key={service} className="rounded-full bg-secondary px-2.5 py-0.5 text-[11px] text-muted-foreground">
                          {service}
                        </span>
                      ))}
                    </div>
                  ) : null}
                  {referral.note ? (
                    <p className="mt-2 text-xs text-muted-foreground">ملاحظة: {referral.note}</p>
                  ) : null}
                  <p className="mt-2 text-[11px] text-muted-foreground">{date(referral.createdAt)}</p>
                </div>

                <div className="flex flex-col items-end gap-2">
                  <Badge variant="outline">
                    {REFERRAL_STATUS_LABELS[referral.status as ReferralStatus] ?? referral.status}
                  </Badge>
                  <a
                    href={`tel:${referral.clientPhone}`}
                    className="inline-flex items-center gap-1.5 rounded-md border border-border bg-card px-3 py-1.5 text-xs font-semibold hover:bg-secondary"
                  >
                    <Phone className="size-3.5" />
                    اتصال بالعميل
                  </a>
                  <a
                    href={`https://wa.me/${referral.clientPhone.replace(/\D/g, "")}`}
                    target="_blank"
                    rel="noopener noreferrer"
                    className="inline-flex items-center gap-1.5 rounded-md bg-primary px-3 py-1.5 text-xs font-semibold text-primary-foreground hover:bg-primary/90"
                  >
                    واتساب
                  </a>
                  <form action={updateReferralStatusAction} className="flex items-center gap-2">
                    <input type="hidden" name="id" value={referral.id} />
                    <select
                      name="status"
                      defaultValue={referral.status}
                      className={selectClass + " h-8 w-32 text-xs"}
                    >
                      {REFERRAL_STATUSES.map((status) => (
                        <option key={status} value={status}>
                          {REFERRAL_STATUS_LABELS[status]}
                        </option>
                      ))}
                    </select>
                    <Button type="submit" size="sm" variant="outline">
                      حفظ
                    </Button>
                  </form>
                </div>
              </div>
            </div>
          ))}
        </div>
      )}
    </div>
  );
}
