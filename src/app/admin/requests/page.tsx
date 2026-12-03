import { Button } from "@/components/ui/button";
import { Badge } from "@/components/ui/badge";
import { selectClass } from "@/components/forms/field";
import { adminLeads, adminPendingReviews, adminQuotes, adminServiceRequests } from "@/modules/admin/queries";
import {
  updateLeadStatusAction,
  updateQuoteStatusAction,
  updateReviewStatusAction,
  updateServiceStatusAction,
} from "@/modules/admin/actions";
import { PLACE_LABELS, SERVICE_LABELS, type PLACE_TYPES, type SERVICE_KINDS } from "@/lib/options";

export const dynamic = "force-dynamic";

type PlaceKey = (typeof PLACE_TYPES)[number];
type ServiceKey = (typeof SERVICE_KINDS)[number];

function date(value: Date) {
  return new Intl.DateTimeFormat("ar-SA", { dateStyle: "medium", timeStyle: "short" }).format(value);
}

export default async function AdminRequestsPage() {
  const [quotes, services, leads, reviews] = await Promise.all([
    adminQuotes(),
    adminServiceRequests(),
    adminLeads(),
    adminPendingReviews(),
  ]);

  return (
    <div className="space-y-8">
      <div>
        <h1 className="text-2xl font-bold">الطلبات الواردة</h1>
        <p className="text-sm text-muted-foreground">عروض الأسعار، طلبات الخدمة، ورسائل التواصل.</p>
      </div>

      <section className="space-y-3">
        <h2 className="text-lg font-semibold">عروض الأسعار ({quotes.length})</h2>
        {quotes.length === 0 ? (
          <p className="rounded-xl border border-dashed p-6 text-sm text-muted-foreground">لا توجد طلبات.</p>
        ) : (
          <div className="space-y-3">
            {quotes.map((quote) => (
              <div key={quote.id} className="rounded-xl border bg-card p-4">
                <div className="flex flex-wrap items-start justify-between gap-3">
                  <div>
                    <p className="font-semibold">{quote.contactName} <span className="text-xs font-normal text-muted-foreground">{quote.number}</span></p>
                    <p className="text-xs text-muted-foreground">{quote.phone} · {date(quote.createdAt)}</p>
                  </div>
                  <Badge variant="outline">{quote.status}</Badge>
                  <form action={updateQuoteStatusAction} className="flex items-center gap-2">
                    <input type="hidden" name="id" value={quote.id} />
                    <select name="status" defaultValue={quote.status} className={selectClass + " h-9 w-36"}>
                      {["requested", "quoted", "won", "lost"].map((status) => (
                        <option key={status} value={status}>{status}</option>
                      ))}
                    </select>
                    <Button type="submit" size="sm" variant="outline">تحديث</Button>
                  </form>
                </div>
                {quote.note ? <p className="mt-2 whitespace-pre-line text-sm text-muted-foreground">{quote.note}</p> : null}
              </div>
            ))}
          </div>
        )}
      </section>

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
                      {SERVICE_LABELS[request.kind as ServiceKey] ?? request.kind} — {PLACE_LABELS[request.placeType as PlaceKey] ?? request.placeType}
                    </p>
                    <p className="text-xs text-muted-foreground">
                      {request.name} · {request.phone} · {request.city}
                      {request.preferredAt ? ` · ${date(request.preferredAt)}` : ""}
                    </p>
                  </div>
                  <form action={updateServiceStatusAction} className="flex items-center gap-2">
                    <input type="hidden" name="id" value={request.id} />
                    <select name="status" defaultValue={request.status} className={selectClass + " h-9 w-36"}>
                      {["new", "contacted", "scheduled", "done", "cancelled"].map((status) => (
                        <option key={status} value={status}>{status}</option>
                      ))}
                    </select>
                    <Button type="submit" size="sm" variant="outline">تحديث</Button>
                  </form>
                </div>
                {request.note ? <p className="mt-2 text-sm text-muted-foreground">{request.note}</p> : null}
              </div>
            ))}
          </div>
        )}
      </section>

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
                    <select name="status" defaultValue={lead.status} className={selectClass + " h-9 w-36"}>
                      {["new", "read", "replied", "closed"].map((status) => (
                        <option key={status} value={status}>{status}</option>
                      ))}
                    </select>
                    <Button type="submit" size="sm" variant="outline">تحديث</Button>
                  </form>
                </div>
                {lead.message ? <p className="mt-2 whitespace-pre-line text-sm text-muted-foreground">{lead.message}</p> : null}
              </div>
            ))}
          </div>
        )}
      </section>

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
                      <Button type="submit" size="sm">اعتماد</Button>
                    </form>
                    <form action={updateReviewStatusAction}>
                      <input type="hidden" name="id" value={review.id} />
                      <input type="hidden" name="status" value="rejected" />
                      <Button type="submit" size="sm" variant="outline">رفض</Button>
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
