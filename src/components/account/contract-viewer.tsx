"use client";

import { useState } from "react";
import { CheckCircle2, FileSignature, Printer, ShieldCheck } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Badge } from "@/components/ui/badge";
import { agreeContractAction } from "@/modules/contracts/actions";
import { CONTRACT_STATUS_LABELS, type ContractStatus } from "@/lib/labels";

export type ContractView = {
  number: string;
  status: string;
  sections: { title: string; lines: string[] }[];
  clientName: string;
  agreedAt: string | null;
  sentAt: string | null;
};

export function ContractViewer({ contract }: { contract: ContractView }) {
  const [confirming, setConfirming] = useState(false);

  const status = contract.status as ContractStatus;
  const isAgreed = status === "agreed";
  const canSign = status === "sent" || status === "draft";

  return (
    <div className="overflow-hidden rounded-2xl border border-border bg-card shadow-sm">
      {/* ── ترويسة العقد ─────────────────────────────────────────── */}
      <div className="relative overflow-hidden bg-primary px-6 py-8 text-primary-foreground">
        <div
          aria-hidden
          className="pointer-events-none absolute -left-16 -top-16 size-56 rounded-full bg-white/5"
        />
        <div
          aria-hidden
          className="pointer-events-none absolute -bottom-24 -right-10 size-64 rounded-full bg-white/5"
        />
        <div className="relative">
          <div className="flex flex-wrap items-start justify-between gap-3">
            <div>
              <p className="text-[11px] font-semibold uppercase tracking-[0.2em] text-primary-foreground/70">
                عقد اتفاقية خدمات
              </p>
              <h2 className="mt-1.5 text-xl font-bold sm:text-2xl">
                عقد تشغيل وصيانة وتوريد منتجات النظافة
              </h2>
              <p className="mt-1 text-sm text-primary-foreground/80">
                رقم العقد: <span dir="ltr">{contract.number}</span>
              </p>
            </div>
            <Badge
              variant="secondary"
              className="bg-white/15 text-primary-foreground hover:bg-white/20"
            >
              {CONTRACT_STATUS_LABELS[status] ?? contract.status}
            </Badge>
          </div>

          <div className="mt-6 grid gap-3 sm:grid-cols-3">
            <div className="rounded-xl bg-white/10 px-4 py-3">
              <p className="text-[11px] text-primary-foreground/70">الطرف الأول</p>
              <p className="mt-0.5 text-sm font-semibold">شركة راحتك للتشغيل والصيانة</p>
            </div>
            <div className="rounded-xl bg-white/10 px-4 py-3">
              <p className="text-[11px] text-primary-foreground/70">الطرف الثاني (العميل)</p>
              <p className="mt-0.5 text-sm font-semibold">{contract.clientName || "—"}</p>
            </div>
            <div className="rounded-xl bg-white/10 px-4 py-3">
              <p className="text-[11px] text-primary-foreground/70">حالة التوقيع</p>
              <p className="mt-0.5 text-sm font-semibold">
                {isAgreed ? "موقّع إلكترونياً" : "بانتظار موافقة العميل"}
              </p>
            </div>
          </div>
        </div>
      </div>

      {/* ── بنود العقد ───────────────────────────────────────────── */}
      <div className="max-h-[520px] overflow-y-auto border-b border-border bg-background px-6 py-6">
        <div className="space-y-6">
          {contract.sections.map((section) => (
            <section key={section.title}>
              <h3 className="mb-2 flex items-center gap-2 text-sm font-bold text-primary">
                <span className="grid size-6 place-items-center rounded-full bg-primary/10 text-[11px]">
                  {section.title.match(/\d+/)?.[0] ?? ""}
                </span>
                {section.title}
              </h3>
              <div className="space-y-1.5 rounded-lg border border-border/70 bg-card/60 px-4 py-3">
                {section.lines.map((line, index) => (
                  <p key={index} className="text-[13px] leading-7 text-foreground/85">
                    {line}
                  </p>
                ))}
              </div>
            </section>
          ))}
        </div>
      </div>

      {/* ── التوقيع ──────────────────────────────────────────────── */}
      <div className="bg-secondary/40 px-6 py-6">
        {isAgreed ? (
          <div className="flex flex-wrap items-center justify-between gap-4">
            <div className="flex items-center gap-3">
              <span className="grid size-11 place-items-center rounded-full bg-primary/10 text-primary">
                <CheckCircle2 className="size-6" strokeWidth={1.7} />
              </span>
              <div>
                <p className="text-sm font-bold text-primary">تم التوقيع الإلكتروني</p>
                <p className="text-xs text-muted-foreground">
                  وافقت على بنود العقد بتاريخ{" "}
                  {contract.agreedAt ? new Date(contract.agreedAt).toLocaleDateString("ar-SA") : "—"}
                </p>
              </div>
            </div>
            <Button variant="outline" size="sm" onClick={() => window.print()}>
              <Printer className="size-4" />
              طباعة / حفظ PDF
            </Button>
          </div>
        ) : (
          <div className="flex flex-wrap items-center justify-between gap-4">
            <div className="flex items-center gap-3">
              <span className="grid size-11 place-items-center rounded-full bg-primary/10 text-primary">
                <ShieldCheck className="size-6" strokeWidth={1.7} />
              </span>
              <div>
                <p className="text-sm font-bold">موافقتك على بنود العقد</p>
                <p className="text-xs text-muted-foreground">
                  التوقيع الإلكتروني يعني موافقتك — تعديل أي بند يتم بتواصل من فريق المبيعات.
                </p>
              </div>
            </div>
            {confirming ? (
              <form action={agreeContractAction} className="flex items-center gap-2">
                <input type="hidden" name="contractNumber" value={contract.number} />
                <Button type="submit" size="sm">
                  <FileSignature className="size-4" />
                  تأكيد الموافقة والتوقيع
                </Button>
                <Button type="button" size="sm" variant="ghost" onClick={() => setConfirming(false)}>
                  إلغاء
                </Button>
              </form>
            ) : (
              <Button size="sm" disabled={!canSign} onClick={() => setConfirming(true)}>
                <FileSignature className="size-4" />
                أوافق على بنود العقد
              </Button>
            )}
          </div>
        )}
      </div>
    </div>
  );
}
