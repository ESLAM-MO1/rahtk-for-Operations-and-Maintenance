"use client";

import { useRef, useState } from "react";
import { Download, FileText, ChevronDown, ChevronUp } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Badge } from "@/components/ui/badge";
import type { ContractSection } from "@/lib/contract-sections";

export function ContractDocument({
  number,
  sections,
  clientName,
  printableId = "contract-document",
}: {
  number: string;
  sections: ContractSection[];
  clientName: string;
  printableId?: string;
}) {
  return (
    <div
      id={printableId}
      dir="rtl"
      className="overflow-hidden rounded-2xl border border-border bg-white text-right shadow-sm"
    >
      <div className="bg-[#0d5138] px-6 py-7 text-white sm:px-9">
        <div className="flex flex-wrap items-start justify-between gap-3">
          <div>
            <p className="text-[11px] font-semibold tracking-[0.18em] text-emerald-200/80">
              عقد اتفاقية خدمات
            </p>
            <h3 className="mt-2 text-xl font-bold sm:text-2xl">
              عقد تشغيل وصيانة وتوريد منتجات النظافة
            </h3>
            <p className="mt-2 text-sm text-emerald-100/80">
              شركة راحتك للتشغيل والصيانة — الرياض، المملكة العربية السعودية
            </p>
          </div>
          <Badge className="bg-white/15 text-white hover:bg-white/20" dir="ltr">
            {number}
          </Badge>
        </div>
      </div>

      <div className="space-y-5 px-6 py-7 text-[13px] leading-8 text-slate-700 sm:px-9 sm:text-sm">
        <p className="rounded-xl bg-emerald-50 px-4 py-3 text-[13px] font-semibold text-[#0d5138]">
          الطرف الثاني (العميل): {clientName}
        </p>
        {sections.map((section) => (
          <section key={section.title}>
            <h4 className="mb-2 border-b border-emerald-100 pb-1.5 text-sm font-bold text-[#123d2b]">
              {section.title}
            </h4>
            <ul className="space-y-1">
              {section.lines.filter(Boolean).map((line, index) => (
                <li key={index} className="flex gap-2">
                  <span className="mt-2 size-1.5 shrink-0 rounded-full bg-emerald-500" />
                  <span>{line}</span>
                </li>
              ))}
            </ul>
          </section>
        ))}
        <div className="mt-6 grid gap-4 border-t border-slate-200 pt-5 sm:grid-cols-2">
          <p className="text-xs text-slate-600">
            الطرف الأول: شركة راحتك للتشغيل والصيانة
            <br />التوقيع: ................... التاريخ: ...................
          </p>
          <p className="text-xs text-slate-600">
            الطرف الثاني: {clientName}
            <br />التوقيع الإلكتروني: [أوافق على بنود العقد]
          </p>
        </div>
      </div>
    </div>
  );
}

export function ContractSection({
  number,
  sections,
  clientName,
}: {
  number: string;
  sections: ContractSection[];
  clientName: string;
}) {
  const [expanded, setExpanded] = useState(false);
  const [downloading, setDownloading] = useState(false);
  const printableRef = useRef<HTMLDivElement>(null);

  async function downloadPdf() {
    setExpanded(true);
    setDownloading(true);
    try {
      // Wait for the expanded DOM to paint before capturing it.
      await new Promise((resolve) => requestAnimationFrame(() => requestAnimationFrame(resolve)));
      const target = printableRef.current;
      if (!target) return;
      const [{ default: html2canvas }, { jsPDF }] = await Promise.all([
        import("html2canvas"),
        import("jspdf"),
      ]);
      const canvas = await html2canvas(target, { scale: 2, backgroundColor: "#ffffff", useCORS: true });
      const pdf = new jsPDF({ orientation: "portrait", unit: "mm", format: "a4" });
      const width = pdf.internal.pageSize.getWidth();
      const height = (canvas.height * width) / canvas.width;
      const image = canvas.toDataURL("image/png");
      let remaining = height;
      let offset = 0;
      pdf.addImage(image, "PNG", 0, 0, width, height);
      remaining -= pdf.internal.pageSize.getHeight();
      while (remaining > 0) {
        offset -= pdf.internal.pageSize.getHeight();
        pdf.addPage();
        pdf.addImage(image, "PNG", 0, offset, width, height);
        remaining -= pdf.internal.pageSize.getHeight();
      }
      pdf.save(`rahtk-contract-${number}.pdf`);
    } finally {
      setDownloading(false);
    }
  }

  return (
    <section className="overflow-hidden rounded-2xl border border-primary/20 bg-card shadow-sm">
      <div className="flex flex-wrap items-center justify-between gap-4 bg-gradient-to-l from-[#0d5138] to-[#14664a] px-6 py-5 text-white">
        <div className="flex items-center gap-3">
          <span className="grid size-10 place-items-center rounded-xl bg-white/15">
            <FileText className="size-5" />
          </span>
          <div>
            <h2 className="text-lg font-bold">نموذج عقد الاتفاقية</h2>
            <p className="mt-0.5 text-xs text-emerald-100/80">
              راجع البنود كاملة قبل إرسال طلب عرض السعر — 13 مادة معتمدة
            </p>
          </div>
        </div>
        <Button
          type="button"
          size="sm"
          variant="secondary"
          disabled={downloading}
          onClick={downloadPdf}
          className="bg-white/15 text-white hover:bg-white/25"
        >
          <Download className="size-4" />
          {downloading ? "جاري التحميل..." : "تحميل PDF"}
        </Button>
      </div>

      <div className="px-6 py-4">
        <button
          type="button"
          onClick={() => setExpanded((value) => !value)}
          className="flex w-full items-center justify-between gap-3 text-sm font-semibold text-[#0d5138]"
        >
          {expanded ? "إخفاء بنود العقد" : "اطّلع على بنود العقد كاملة"}
          {expanded ? <ChevronUp className="size-4" /> : <ChevronDown className="size-4" />}
        </button>
      </div>

      {expanded ? (
        <div className="border-t border-border bg-secondary/30 px-3 py-5 sm:px-5" ref={printableRef}>
          <ContractDocument number={number} sections={sections} clientName={clientName} />
        </div>
      ) : null}
    </section>
  );
}
