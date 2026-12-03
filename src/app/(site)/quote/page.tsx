import type { Metadata } from "next";
import Link from "next/link";
import { FileText, MessageCircle, Phone, Timer } from "lucide-react";
import { QuoteForm } from "@/components/forms/quote-form";
import { listFaqs } from "@/modules/content/queries";
import { env } from "@/lib/env";

export const metadata: Metadata = {
  title: "طلب عرض سعر",
  description: "اطلب عرض سعر جملة لمنتجات راحتك للمدارس والمساجد والفنادق والشركات.",
};

export const dynamic = "force-dynamic";

export default async function QuotePage() {
  const faqs = await listFaqs("general");

  return (
    <div className="mx-auto max-w-7xl space-y-14 px-4 py-10">
      <header className="max-w-3xl space-y-3">
        <p className="text-[11px] font-semibold uppercase tracking-[0.18em] text-primary/70">طلب عرض سعر</p>
        <h1 className="text-3xl font-bold sm:text-4xl">طلب عرض سعر</h1>
        <p className="text-base leading-8 text-muted-foreground">
          للطلبات المؤسسية والجملة: اكتب المنتجات والكميات التقريبية، وفريق المبيعات يجهز لك عرض سعر رسمي بفاتورة
          ضريبية.
        </p>
      </header>

      <div className="grid gap-10 lg:grid-cols-[1.5fr_1fr]">
        <section className="space-y-4">
          <div className="rounded-xl border border-primary/25 bg-primary/5 px-5 py-4">
            <p className="text-sm font-semibold text-primary">نموذج عقد الاتفاقية</p>
            <p className="mt-1 text-xs leading-6 text-muted-foreground">
              يمكنك مراجعة بنود العقد كاملة قبل إرسال طلب عرض السعر.
            </p>
            <Link
              href="/contract"
              className="mt-3 inline-flex items-center gap-1.5 text-sm font-semibold text-primary hover:underline"
            >
              <FileText className="size-4" />
              اطّلع على نموذج العقد
            </Link>
          </div>
          <div className="rounded-xl border border-border bg-card p-6 shadow-sm sm:p-8">
            <QuoteForm />
          </div>
        </section>

        <aside className="space-y-8">
          <div className="rounded-xl border border-border bg-card p-6 shadow-sm">
            <h2 className="font-bold">كيف يمشي الطلب؟</h2>
            <ol className="mt-4 space-y-3 text-sm text-muted-foreground">
              {[
                { icon: FileText, text: "ترسل المنتجات والكميات." },
                { icon: Timer, text: "نراجع التوفر ونجهز العرض خلال يوم عمل." },
                { icon: Phone, text: "نأكد التفاصيل والتوصيل معك." },
              ].map((item) => (
                <li key={item.text} className="flex items-start gap-2.5">
                  <item.icon className="mt-0.5 size-4 shrink-0 text-primary" strokeWidth={1.5} />
                  {item.text}
                </li>
              ))}
            </ol>
          </div>

          <div className="rounded-xl border border-border bg-card p-6 shadow-sm">
            <h2 className="font-bold">تفضل الاتصال المباشر؟</h2>
            <p className="mt-2 text-sm text-muted-foreground">فريق المبيعات من 9 صباحاً إلى 6 مساءً.</p>
            <a
              href={`https://wa.me/${env.WHATSAPP_NUMBER}`}
              className="mt-4 inline-flex items-center gap-2 rounded-md bg-primary px-4 py-2 text-sm font-semibold text-primary-foreground transition-colors hover:bg-primary/90"
            >
              <MessageCircle className="size-4" />
              واتساب المبيعات
            </a>
          </div>

          {faqs.length > 0 ? (
            <div className="rounded-xl border border-border bg-card p-6 shadow-sm">
              <h2 className="font-bold">أسئلة متكررة</h2>
              <div className="mt-4 space-y-3">
                {faqs.slice(0, 3).map((faq) => (
                  <details key={faq.id} className="group">
                    <summary className="cursor-pointer list-none text-sm font-semibold marker:hidden">
                      {faq.question}
                    </summary>
                    <p className="mt-1.5 text-xs leading-6 text-muted-foreground">{faq.answer}</p>
                  </details>
                ))}
              </div>
            </div>
          ) : null}
        </aside>
      </div>
    </div>
  );
}
