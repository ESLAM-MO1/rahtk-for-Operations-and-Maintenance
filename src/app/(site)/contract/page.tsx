import type { Metadata } from "next";
import Link from "next/link";
import { ArrowRight, FileText } from "lucide-react";
import { ContractViewer } from "@/components/account/contract-viewer";
import { buildContractSections } from "@/lib/contract-sections";
import { emptyContractData } from "@/lib/contract-template";

export const metadata: Metadata = {
  title: "نموذج عقد الاتفاقية",
  description: "نموذج عقد اتفاقية خدمات التشغيل والصيانة وتوريد منتجات النظافة لشركة راحتك.",
};

export default function ContractTemplatePage() {
  return (
    <div className="mx-auto max-w-4xl space-y-6 px-4 py-10">
      <Link
        href="/quote"
        className="inline-flex items-center gap-1.5 text-sm text-muted-foreground hover:text-primary"
      >
        <ArrowRight className="size-4" />
        رجوع إلى طلب عرض السعر
      </Link>

      <header className="space-y-2">
        <p className="flex items-center gap-2 text-xs font-semibold text-primary">
          <FileText className="size-4" />
          مستندات راحتك
        </p>
        <h1 className="text-2xl font-bold sm:text-3xl">نموذج عقد الاتفاقية</h1>
        <p className="text-sm leading-7 text-muted-foreground">
          هذا نموذج توضيحي لعقد الاتفاقية الذي تُبرمه شركة راحتك للتشغيل والصيانة مع عملائها.
          البنود أدناه هي النسخة المعتمدة، ويمكنك مراجعتها قبل تقديم طلب عرض السعر.
        </p>
      </header>

      <ContractViewer
        contract={{
          number: "نموذج",
          status: "draft",
          sections: buildContractSections(emptyContractData),
          clientName: "اسم العميل / المنشأة",
          agreedAt: null,
          sentAt: null,
        }}
      />
    </div>
  );
}
