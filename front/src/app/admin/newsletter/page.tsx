import { Badge } from "@/components/ui/badge";
import { NewsletterComposer } from "@/components/admin/newsletter-composer";
import { db } from "@/lib/db";
import { getCampaigns } from "@/modules/newsletter/schedule";

export const dynamic = "force-dynamic";

function date(value: Date) {
  return new Intl.DateTimeFormat("ar-SA", { dateStyle: "medium", timeStyle: "short" }).format(value);
}

export default async function AdminNewsletterPage() {
  const subscribers = await db.newsletterSubscriber.findMany({
    orderBy: { createdAt: "desc" },
    take: 500,
  });
  const active = subscribers.filter((item) => item.isActive);
  const campaigns = await getCampaigns();

  return (
    <div className="space-y-6">
      <div>
        <h1 className="text-2xl font-bold">مشتركو النشرة البريدية</h1>
        <p className="text-sm text-muted-foreground">
          {active.length} مشترك نشط من أصل {subscribers.length}.
        </p>
      </div>

      {subscribers.length === 0 ? (
        <p className="rounded-xl border border-dashed p-8 text-center text-sm text-muted-foreground">
          ما في مشتركين حتى الآن.
        </p>
      ) : (
        <div className="overflow-hidden rounded-xl border border-border bg-card">
          <table className="w-full text-start text-sm">
            <thead className="bg-secondary/50">
              <tr>
                <th className="px-4 py-3 text-start font-semibold">البريد الإلكتروني</th>
                <th className="px-4 py-3 text-start font-semibold">الاسم</th>
                <th className="px-4 py-3 text-start font-semibold">المصدر</th>
                <th className="px-4 py-3 text-start font-semibold">تاريخ الاشتراك</th>
                <th className="px-4 py-3 text-start font-semibold">الحالة</th>
              </tr>
            </thead>
            <tbody>
              {subscribers.map((subscriber) => (
                <tr key={subscriber.id} className="border-t border-border">
                  <td className="px-4 py-3" dir="ltr">
                    {subscriber.email}
                  </td>
                  <td className="px-4 py-3">{subscriber.name ?? "—"}</td>
                  <td className="px-4 py-3 text-muted-foreground">{subscriber.source}</td>
                  <td className="px-4 py-3 text-muted-foreground">{date(subscriber.createdAt)}</td>
                  <td className="px-4 py-3">
                    <Badge variant={subscriber.isActive ? "outline" : "secondary"}>
                      {subscriber.isActive ? "نشط" : "موقوف"}
                    </Badge>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}

      {campaigns.length > 0 ? (
        <div className="overflow-hidden rounded-xl border border-border bg-card">
          <div className="border-b border-border bg-secondary/50 px-4 py-3">
            <h2 className="text-sm font-bold">النشرات الدورية المجدولة ({campaigns.length})</h2>
          </div>
          <table className="w-full text-start text-sm">
            <thead className="bg-secondary/30">
              <tr>
                <th className="px-4 py-2 text-start font-semibold">العنوان</th>
                <th className="px-4 py-2 text-start font-semibold">التكرار</th>
                <th className="px-4 py-2 text-start font-semibold">الإرسال القادم</th>
              </tr>
            </thead>
            <tbody>
              {campaigns.map((campaign) => (
                <tr key={campaign.id} className="border-t border-border">
                  <td className="px-4 py-2">{campaign.subject}</td>
                  <td className="px-4 py-2 text-muted-foreground">
                    {campaign.frequency === "weekly" ? "أسبوعي" : "شهري"}
                  </td>
                  <td className="px-4 py-2 text-muted-foreground" dir="ltr">
                    {new Date(campaign.nextRunAt).toLocaleString("en-GB")}
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      ) : null}

      <NewsletterComposer count={active.length} />
    </div>
  );
}
