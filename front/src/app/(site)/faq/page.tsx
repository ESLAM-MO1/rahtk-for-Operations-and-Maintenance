import type { Metadata } from "next";
import Link from "next/link";
import { listFaqs, getContactInfo } from "@/modules/content/queries";

export const metadata: Metadata = {
  title: "الأسئلة الشائعة",
  description: "الأسئلة الشائعة عن راحتك للتشغيل والصيانة: الخدمات، المنتجات، الطلب، التوصيل، الدفع، والعقود.",
};

export const dynamic = "force-dynamic";

export default async function FaqPage() {
  const faqs = await listFaqs("general");
  const contact = await getContactInfo();

  return (
    <div className="mx-auto max-w-3xl space-y-10 px-4 py-10">
      <header className="space-y-2 text-center">
        <h1 className="text-3xl font-bold sm:text-4xl">الأسئلة الشائعة</h1>
        <p className="text-base font-semibold text-foreground">راحتك للتشغيل والصيانة</p>
        <p className="text-sm font-semibold text-primary">منظومة واحدة | علامة واحدة | وعد واحد: راحتك</p>
      </header>

      <div className="space-y-3">
        {faqs.map((faq) => (
          <details key={faq.id} className="group rounded-xl border border-border bg-card shadow-sm">
            <summary className="flex cursor-pointer list-none items-center justify-between gap-4 p-5 text-sm font-bold marker:hidden">
              {faq.question}
              <span aria-hidden className="text-muted-foreground transition-transform group-open:rotate-45">+</span>
            </summary>
            <p className="whitespace-pre-line border-t border-border px-5 pb-5 pt-4 text-sm leading-7 text-muted-foreground">{faq.answer}</p>
          </details>
        ))}
      </div>

      <p className="border-t border-border pt-8 text-center text-sm font-bold text-primary">
        راحتك... منظومة واحدة، علامة واحدة، وعد واحد: راحتك
      </p>

      <div className="rounded-2xl bg-secondary/40 p-6 text-center">
        <p className="font-bold">لم تجد إجابتك؟</p>
        <p className="mt-1 text-sm text-muted-foreground">فريقنا يرد على واتساب خلال ساعات العمل، أو راسلنا من صفحة التواصل.</p>
        <div className="mt-4 flex justify-center gap-4">
          <a href={`https://wa.me/${contact.whatsapp}`} className="rounded-md bg-primary px-4 py-2 text-sm font-semibold text-primary-foreground transition-colors hover:bg-primary/90">واتساب</a>
          <Link href="/contact" className="rounded-md border border-border bg-card px-4 py-2 text-sm font-semibold transition-colors hover:bg-secondary">تواصل معنا</Link>
        </div>
      </div>
    </div>
  );
}
