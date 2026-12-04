import type { Metadata } from "next";
import Link from "next/link";
import { notFound, redirect } from "next/navigation";
import { ArrowRight, FileText, MessagesSquare } from "lucide-react";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { ChatThread } from "@/components/account/chat-thread";
import { ContractViewer } from "@/components/account/contract-viewer";
import { db } from "@/lib/db";
import { getSessionUser } from "@/lib/session";
import { listChatMessages } from "@/modules/chat/queries";
import { getContractByQuote } from "@/modules/contracts/queries";
import { buildContractSections } from "@/lib/contract-sections";
import { emptyContractData, type ContractData } from "@/lib/contract-template";
import { formatNationalAddress } from "@/lib/national-address";
import {
  ENTITY_LABELS,
  QUOTE_STATUS_LABELS,
  type EntityType,
  type QuoteStatus,
} from "@/lib/labels";

export const metadata: Metadata = { title: "عرض السعر" };
export const dynamic = "force-dynamic";

function formatDate(value: Date | null) {
  if (!value) return "—";
  return new Intl.DateTimeFormat("ar-SA", { dateStyle: "medium", timeStyle: "short" }).format(value);
}

export default async function QuoteDetailPage({ params }: { params: Promise<{ number: string }> }) {
  const { number } = await params;
  const user = await getSessionUser();
  if (!user) redirect("/account");

  const quote = await db.quote.findUnique({
    where: { number },
    include: {
      items: true,
      contract: true,
    },
  });

  if (!quote) notFound();
  // A customer may only see their own quotes.
  if (quote.userId !== user.id) redirect("/account");

  const messages = await listChatMessages(quote.id);
  const contract = quote.contract ?? (await getContractByQuote(quote.id));

  const contractData: ContractData = {
    ...emptyContractData,
    ...((contract?.data as Partial<ContractData> | null) ?? {}),
    clientName: contract?.clientName ?? quote.contactName,
    email: contract?.clientEmail ?? quote.email ?? "",
    phone: contract?.phone ?? quote.phone,
    entityType: contract?.entityType ?? quote.placeType,
    entityName: contract?.entityName ?? quote.entityName ?? "",
    crNumber: quote.crNumber ?? "",
    address: (() => {
      const formatted = formatNationalAddress({
        city: quote.city ?? "",
        district: quote.district ?? "",
        street: quote.street ?? "",
        buildingNumber: quote.buildingNumber ?? "",
        postalCode: quote.postalCode ?? "",
        additionalNumber: quote.additionalNumber ?? "",
        shortAddress: quote.shortAddress ?? "",
      });
      return formatted !== "—"
        ? formatted.split(" · ").join("\n")
        : [quote.city, quote.address].filter(Boolean).join("، ");
    })(),
  };

  const status = quote.status as QuoteStatus;

  return (
    <div className="mx-auto max-w-4xl space-y-8 px-4 py-10">
      <Link
        href="/account"
        className="inline-flex items-center gap-1.5 text-sm text-muted-foreground hover:text-primary"
      >
        <ArrowRight className="size-4" />
        رجوع إلى حسابي
      </Link>

      {/* ── ملخص العرض ──────────────────────────────────────────── */}
      <header className="overflow-hidden rounded-2xl border border-border bg-card shadow-sm">
        <div className="flex flex-wrap items-start justify-between gap-4 bg-primary px-6 py-6 text-primary-foreground">
          <div>
            <p className="text-[11px] font-semibold uppercase tracking-[0.18em] text-primary-foreground/70">
              طلب عرض السعر
            </p>
            <h1 className="mt-1 text-xl font-bold sm:text-2xl">
              عرض السعر <span dir="ltr">{quote.number}</span>
            </h1>
            <p className="mt-1 text-sm text-primary-foreground/80">
              {ENTITY_LABELS[quote.placeType as EntityType] ?? quote.placeType}
              {quote.entityName ? ` — ${quote.entityName}` : ""}
            </p>
          </div>
          <Badge variant="secondary" className="bg-white/15 text-primary-foreground hover:bg-white/20">
            {QUOTE_STATUS_LABELS[status] ?? quote.status}
          </Badge>
        </div>

        <dl className="grid gap-px bg-border sm:grid-cols-2 lg:grid-cols-4">
          {[
            { label: "اسم العميل", value: quote.contactName },
            { label: "رقم الجوال", value: quote.phone, ltr: true },
            { label: "البريد الإلكتروني", value: quote.email ?? "—", ltr: true },
            { label: "تاريخ الطلب", value: formatDate(quote.createdAt) },
          ].map((row) => (
            <div key={row.label} className="bg-card px-5 py-4">
              <dt className="text-xs text-muted-foreground">{row.label}</dt>
              <dd className="mt-1 text-sm font-semibold" dir={row.ltr ? "ltr" : undefined}>
                {row.value}
              </dd>
            </div>
          ))}
        </dl>

        {quote.note ? (
          <div className="border-t border-border px-6 py-5">
            <p className="text-xs font-semibold text-muted-foreground">تفاصيل الطلب</p>
            <p className="mt-1.5 whitespace-pre-line text-sm leading-7 text-foreground/85">{quote.note}</p>
          </div>
        ) : null}
      </header>

      {/* ── المحادثة ────────────────────────────────────────────── */}
      <section className="space-y-3">
        <div className="flex items-center gap-2">
          <MessagesSquare className="size-5 text-primary" strokeWidth={1.7} />
          <h2 className="text-lg font-bold">المحادثة مع فريق المبيعات</h2>
        </div>
        <ChatThread
          quoteId={quote.id}
          quoteNumber={quote.number}
          messages={messages.map((message) => ({
            id: message.id,
            body: message.body,
            authorRole: message.authorRole,
            kind: message.kind,
            createdAt: message.createdAt.toISOString(),
          }))}
        />
      </section>

      {/* ── العقد ───────────────────────────────────────────────── */}
      <section className="space-y-3">
        <div className="flex items-center gap-2">
          <FileText className="size-5 text-primary" strokeWidth={1.7} />
          <h2 className="text-lg font-bold">نموذج عقد الاتفاقية</h2>
        </div>

        {contract && contract.status !== "draft" ? (
          <ContractViewer
            contract={{
              number: contract.number,
              status: contract.status,
              sections: buildContractSections(contractData),
              clientName: contractData.clientName,
              agreedAt: contract.agreedAt?.toISOString() ?? null,
              sentAt: contract.sentAt?.toISOString() ?? null,
            }}
          />
        ) : (
          <>
            <div className="rounded-xl border border-primary/25 bg-primary/5 px-5 py-4 text-xs leading-6 text-muted-foreground">
              هذا هو نموذج الاتفاقية الذي سيُطبّق على طلبك. يرسل فريق المبيعات النسخة المُعبّأة والتوقيع هنا بعد الاتفاق.
            </div>
            <ContractViewer
              contract={{
                number: contract?.number ?? "نموذج",
                status: "draft",
                sections: buildContractSections(contractData),
                clientName: contractData.clientName,
                agreedAt: null,
                sentAt: null,
              }}
            />
          </>
        )}
      </section>

      <div className="flex justify-center">
        <Button variant="outline" render={<Link href="/account" />}>
          العودة إلى حسابي
        </Button>
      </div>
    </div>
  );
}
