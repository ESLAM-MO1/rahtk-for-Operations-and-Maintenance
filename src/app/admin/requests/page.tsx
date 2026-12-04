import { Button } from "@/components/ui/button";
import { Badge } from "@/components/ui/badge";
import { selectClass } from "@/components/forms/field";
import { AdminConversation } from "@/components/admin/admin-conversation";
import { adminLeads, adminPendingReviews, adminQuotes, adminServiceRequests } from "@/modules/admin/queries";
import {
  updateLeadStatusAction,
  updateQuoteStatusAction,
  updateReviewStatusAction,
  updateServiceStatusAction,
} from "@/modules/admin/actions";
import { acceptQuoteAction } from "@/modules/chat/actions";
import { listChatMessages } from "@/modules/chat/queries";
import { getContractByQuote } from "@/modules/contracts/queries";
import { PLACE_LABELS, SERVICE_LABELS, type PLACE_TYPES, type SERVICE_KINDS } from "@/lib/options";
import {
  ENTITY_LABELS,
  LEAD_STATUSES,
  LEAD_STATUS_LABELS,
  QUOTE_STATUSES,
  QUOTE_STATUS_LABELS,
  SERVICE_STATUSES,
  SERVICE_STATUS_LABELS,
  type EntityType,
  type LeadStatus,
  type QuoteStatus,
} from "@/lib/labels";
import type { ContractData } from "@/lib/contract-template";
import { formatNationalAddress } from "@/lib/national-address";

export const dynamic = "force-dynamic";

type PlaceKey = (typeof PLACE_TYPES)[number];
type ServiceKey = (typeof SERVICE_KINDS)[number];

function date(value: Date) {
  return new Intl.DateTimeFormat("ar-SA", { dateStyle: "medium", timeStyle: "short" }).format(value);
}

export default async function AdminRequestsPage({
  searchParams,
}: {
  searchParams: Promise<Record<string, string | string[] | undefined>>;
}) {
  const params = await searchParams;
  const [quotes, services, leads, reviews] = await Promise.all([
    adminQuotes(),
    adminServiceRequests(),
    adminLeads(),
    adminPendingReviews(),
  ]);

  // Load the chat thread + contract draft for every quote.
  const quoteDetails = await Promise.all(
    quotes.map(async (quote) => {
      const [messages, contract] = await Promise.all([
        listChatMessages(quote.id),
        getContractByQuote(quote.id),
      ]);
      return { quote, messages, contract };
    }),
  );

  const focus = typeof params.quote === "string" ? params.quote : null;

  return (
    <div className="space-y-8">
      <div>
        <h1 className="text-2xl font-bold">الطلبات الواردة</h1>
        <p className="text-sm text-muted-foreground">عروض الأسعار، طلبات الخدمة، ورسائل التواصل.</p>
      </div>

      {typeof params.accepted === "string" ? (
        <p className="rounded-lg border border-primary/30 bg-primary/5 px-4 py-3 text-sm text-primary">
          تم قبول عرض السعر <span dir="ltr">{params.accepted}</span> — ظهر الطلب في حساب العميل،
          وفُتحت المحادثة وجُهّز نموذج العقد.
        </p>
      ) : null}
      {typeof params.sent === "string" ? (
        <p className="rounded-lg border border-primary/30 bg-primary/5 px-4 py-3 text-sm text-primary">
          تم إرسال العقد <span dir="ltr">{params.sent}</span> للعميل — سيظهر في حسابه بانتظار التوقيع،
          ووصل إشعار لجرس الإدارة وجرس العميل.
          {params.mailfail === "1" ? " ملاحظة: تعذّر تسليم نسخة البريد، راجع إعدادات SMTP." : ""}
        </p>
      ) : null}
      {params.error === "noemail" ? (
        <p className="rounded-lg border border-destructive/30 bg-destructive/5 px-4 py-3 text-sm text-destructive">
          لم يُرسل العقد: لا يوجد بريد إلكتروني للعميل. أدخل بريد الطرف الثاني في نموذج العقد ثم أعد الإرسال.
        </p>
      ) : null}

      {/* ── عروض الأسعار ────────────────────────────────────────── */}
      <section className="space-y-3">
        <h2 className="text-lg font-semibold">عروض الأسعار ({quotes.length})</h2>
        {quotes.length === 0 ? (
          <p className="rounded-xl border border-dashed p-6 text-sm text-muted-foreground">لا توجد طلبات.</p>
        ) : (
          <div className="space-y-3">
            {quoteDetails.map(({ quote, messages, contract }) => {
              const status = quote.status as QuoteStatus;
              const hasThread = messages.length > 0;
              const contractData = (contract?.data as Partial<ContractData> | null) ?? undefined;

              return (
                <div
                  key={quote.id}
                  className={`rounded-xl border bg-card p-4 ${
                    focus === quote.number ? "border-primary ring-2 ring-primary/20" : "border-border"
                  }`}
                >
                  <div className="flex flex-wrap items-start justify-between gap-3">
                    <div>
                      <p className="font-semibold">
                        {quote.contactName}{" "}
                        <span className="text-xs font-normal text-muted-foreground" dir="ltr">
                          {quote.number}
                        </span>
                      </p>
                      <p className="text-xs text-muted-foreground">
                        {ENTITY_LABELS[quote.placeType as EntityType] ?? quote.placeType}
                        {quote.entityName ? ` — ${quote.entityName}` : ""} · {quote.phone} · {date(quote.createdAt)}
                      </p>
                      {(quote.shortAddress || quote.street || quote.address) ? (
                        <p className="mt-1 text-xs text-muted-foreground">
                          {quote.shortAddress || quote.street
                            ? formatNationalAddress({
                                city: quote.city ?? "",
                                district: quote.district ?? "",
                                street: quote.street ?? "",
                                buildingNumber: quote.buildingNumber ?? "",
                                postalCode: quote.postalCode ?? "",
                                additionalNumber: quote.additionalNumber ?? "",
                                shortAddress: quote.shortAddress ?? "",
                              })
                            : quote.address}
                        </p>
                      ) : null}
                    </div>
                    <Badge variant="outline">{QUOTE_STATUS_LABELS[status] ?? quote.status}</Badge>
                  </div>

                  {quote.note ? (
                    <p className="mt-2 whitespace-pre-line text-sm text-muted-foreground">{quote.note}</p>
                  ) : null}

                  <div className="mt-3 flex flex-wrap items-center gap-2 border-t border-border pt-3">
                    <form action={acceptQuoteAction}>
                      <input type="hidden" name="quoteId" value={quote.id} />
                      <Button type="submit" size="sm">
                        قبول الطلب وفتح المحادثة
                      </Button>
                    </form>

                    <form action={updateQuoteStatusAction} className="flex items-center gap-2">
                      <input type="hidden" name="id" value={quote.id} />
                      <select name="status" defaultValue={quote.status} className={selectClass + " h-9 w-44"}>
                        {QUOTE_STATUSES.map((value) => (
                          <option key={value} value={value}>
                            {QUOTE_STATUS_LABELS[value]}
                          </option>
                        ))}
                      </select>
                      <Button type="submit" size="sm" variant="outline">
                        تحديث الحالة
                      </Button>
                    </form>

                    {contract ? (
                      <Badge variant="outline" className="border-primary/40 text-primary">
                        عقد {contract.number} —{" "}
                        {contract.status === "agreed"
                          ? "موقّع"
                          : contract.status === "sent"
                            ? "أُرسل"
                            : "مسودة"}
                      </Badge>
                    ) : null}
                  </div>

                  {/* المحادثة ونموذج العقد */}
                  {hasThread ? (
                    <div className="mt-4">
                      <AdminConversation
                        quoteId={quote.id}
                        quoteNumber={quote.number}
                        contactName={quote.contactName}
                        phone={quote.phone}
                        email={quote.email ?? ""}
                        entityType={quote.placeType}
                        entityName={quote.entityName ?? ""}
                        address={quote.address ?? ""}
                        addressDefaults={{
                          city: quote.city ?? "",
                          district: quote.district ?? "",
                          street: quote.street ?? "",
                          buildingNumber: quote.buildingNumber ?? "",
                          postalCode: quote.postalCode ?? "",
                          additionalNumber: quote.additionalNumber ?? "",
                          shortAddress: quote.shortAddress ?? "",
                        }}
                        contractData={contractData}
                        messages={messages.map((message) => ({
                          id: message.id,
                          body: message.body,
                          authorRole: message.authorRole,
                          kind: message.kind,
                          createdAt: message.createdAt.toISOString(),
                        }))}
                      />
                    </div>
                  ) : null}
                </div>
              );
            })}
          </div>
        )}
      </section>

      {/* ── طلبات الخدمة ────────────────────────────────────────── */}
      <section className="space-y-3">
        <h2 className="text-lg font-semibold">طلبات الخدمة ({services.length})</h2>
        {services.length === 0 ? (
          <p className="rounded-xl border border-dashed p-6 text-sm text-muted-foreground">لا توجد طلبات.</p>
        ) : (
          <div className="space-y-3">
            {services.map((request) => (
              <div key={request.id} className="rounded-xl border bg-card p-4">
                <div className="flex flex-wrap items-start justify-between gap-3">
                  <div>
                    <p className="font-semibold">
                      {SERVICE_LABELS[request.kind as ServiceKey] ?? request.kind} —{" "}
                      {PLACE_LABELS[request.placeType as PlaceKey] ?? request.placeType}
                    </p>
                    <p className="text-xs text-muted-foreground">
                      {request.name} · {request.phone} · {request.city}
                      {request.preferredAt ? ` · ${date(request.preferredAt)}` : ""}
                    </p>
                    {request.shortAddress || request.street ? (
                      <p className="mt-1 text-xs text-muted-foreground">
                        {formatNationalAddress({
                          city: request.city,
                          district: request.district ?? "",
                          street: request.street ?? "",
                          buildingNumber: request.buildingNumber ?? "",
                          postalCode: request.postalCode ?? "",
                          additionalNumber: request.additionalNumber ?? "",
                          shortAddress: request.shortAddress ?? "",
                        })}
                      </p>
                    ) : null}
                  </div>
                  <form action={updateServiceStatusAction} className="flex items-center gap-2">
                    <input type="hidden" name="id" value={request.id} />
                    <select name="status" defaultValue={request.status} className={selectClass + " h-9 w-40"}>
                      {SERVICE_STATUSES.map((value) => (
                        <option key={value} value={value}>
                          {SERVICE_STATUS_LABELS[value]}
                        </option>
                      ))}
                    </select>
                    <Button type="submit" size="sm" variant="outline">
                      تحديث
                    </Button>
                  </form>
                </div>
                {request.note ? <p className="mt-2 text-sm text-muted-foreground">{request.note}</p> : null}
              </div>
            ))}
          </div>
        )}
      </section>

      {/* ── رسائل التواصل ───────────────────────────────────────── */}
      <section className="space-y-3">
        <h2 className="text-lg font-semibold">رسائل التواصل ({leads.length})</h2>
        {leads.length === 0 ? (
          <p className="rounded-xl border border-dashed p-6 text-sm text-muted-foreground">لا توجد رسائل.</p>
        ) : (
          <div className="space-y-3">
            {leads.map((lead) => (
              <div key={lead.id} className="rounded-xl border bg-card p-4">
                <div className="flex flex-wrap items-start justify-between gap-3">
                  <div>
                    <p className="font-semibold">{lead.name}</p>
                    <p className="text-xs text-muted-foreground">
                      {lead.phone}
                      {lead.email ? ` · ${lead.email}` : ""} · {date(lead.createdAt)}
                    </p>
                  </div>
                  <form action={updateLeadStatusAction} className="flex items-center gap-2">
                    <input type="hidden" name="id" value={lead.id} />
                    <select name="status" defaultValue={lead.status} className={selectClass + " h-9 w-40"}>
                      {LEAD_STATUSES.map((value) => (
                        <option key={value} value={value}>
                          {LEAD_STATUS_LABELS[value as LeadStatus]}
                        </option>
                      ))}
                    </select>
                    <Button type="submit" size="sm" variant="outline">
                      تحديث
                    </Button>
                  </form>
                </div>
                {lead.message ? <p className="mt-2 whitespace-pre-line text-sm text-muted-foreground">{lead.message}</p> : null}
              </div>
            ))}
          </div>
        )}
      </section>

      {/* ── تقييمات بانتظار المراجعة ────────────────────────────── */}
      <section className="space-y-3">
        <h2 className="text-lg font-semibold">تقييمات بانتظار المراجعة ({reviews.length})</h2>
        {reviews.length === 0 ? (
          <p className="rounded-xl border border-dashed p-6 text-sm text-muted-foreground">لا توجد تقييمات جديدة.</p>
        ) : (
          <div className="space-y-3">
            {reviews.map((review) => (
              <div key={review.id} className="rounded-xl border bg-card p-4">
                <div className="flex flex-wrap items-start justify-between gap-3">
                  <div>
                    <p className="font-semibold">
                      {review.name}{" "}
                      <span className="text-xs font-normal text-muted-foreground">على {review.product.nameAr}</span>
                    </p>
                    <p className="text-xs text-muted-foreground">
                      {"★".repeat(review.rating)}
                      {"☆".repeat(5 - review.rating)} · {date(review.createdAt)}
                    </p>
                  </div>
                  <div className="flex items-center gap-2">
                    <form action={updateReviewStatusAction}>
                      <input type="hidden" name="id" value={review.id} />
                      <input type="hidden" name="status" value="approved" />
                      <Button type="submit" size="sm">
                        اعتماد
                      </Button>
                    </form>
                    <form action={updateReviewStatusAction}>
                      <input type="hidden" name="id" value={review.id} />
                      <input type="hidden" name="status" value="rejected" />
                      <Button type="submit" size="sm" variant="outline">
                        رفض
                      </Button>
                    </form>
                  </div>
                </div>
                {review.text ? <p className="mt-2 whitespace-pre-line text-sm text-muted-foreground">{review.text}</p> : null}
              </div>
            ))}
          </div>
        )}
      </section>
    </div>
  );
}
