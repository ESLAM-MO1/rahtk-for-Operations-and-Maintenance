import { Trash2 } from "lucide-react";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Textarea } from "@/components/ui/textarea";
import { Field } from "@/components/forms/field";
import { adminFaqs, adminSections } from "@/modules/admin/queries";
import { deleteFaqAction, saveFaqAction, saveSectionAction } from "@/modules/admin/actions";

export const dynamic = "force-dynamic";

export default async function AdminContentPage() {
  const [sections, faqs] = await Promise.all([adminSections(), adminFaqs()]);

  return (
    <div className="space-y-8">
      <div>
        <h1 className="text-2xl font-bold">المحتوى والأسئلة</h1>
        <p className="text-sm text-muted-foreground">أقسام الصفحة الرئيسية والأسئلة الشائعة.</p>
      </div>

      <section className="space-y-3">
        <h2 className="text-lg font-semibold">أقسام الصفحة الرئيسية ({sections.length})</h2>
        <p className="text-xs text-muted-foreground">
          المحتوى مخزّن بصيغة JSON. عدّل القيم النصية فقط وتجنّب كسر التنسيق.
        </p>
        <div className="grid gap-3">
          {sections.map((section) => (
            <form key={section.id} action={saveSectionAction} className="space-y-3 rounded-xl border bg-card p-4">
              <input type="hidden" name="pageSlug" value={section.pageSlug} />
              <input type="hidden" name="key" value={section.key} />
              <div className="flex flex-wrap items-center gap-2">
                <p className="font-semibold">{section.key}</p>
                <Badge variant="outline">{section.type}</Badge>
                <Badge variant="secondary">{section.pageSlug}</Badge>
              </div>
              <Textarea name="payload" rows={Math.min(14, JSON.stringify(section.payload, null, 2).split("\n").length + 1)} defaultValue={JSON.stringify(section.payload, null, 2)} className="font-mono text-xs" dir="ltr" />
              <div className="flex items-center justify-between gap-3">
                <input type="hidden" name="type" value={section.type} />
                <Button type="submit" size="sm" variant="outline">حفظ القسم</Button>
              </div>
            </form>
          ))}
        </div>
      </section>

      <section className="space-y-3">
        <h2 className="text-lg font-semibold">الأسئلة الشائعة ({faqs.length})</h2>
        <div className="grid gap-3">
          {faqs.map((faq) => (
            <form key={faq.id} action={saveFaqAction} className="space-y-3 rounded-xl border bg-card p-4">
              <input type="hidden" name="id" value={faq.id} />
              <div className="grid gap-3 sm:grid-cols-[1fr_auto]">
                <Field label="السؤال" htmlFor={`q-${faq.id}`}>
                  <Input id={`q-${faq.id}`} name="question" defaultValue={faq.question} required />
                </Field>
                <div className="flex items-end gap-3">
                  <label className="inline-flex items-center gap-2 pb-2.5 text-sm">
                    <input type="checkbox" name="isActive" defaultChecked={faq.isActive} className="size-4 accent-primary" />
                    ظاهر
                  </label>
                  <Button type="submit" variant="outline" size="sm">حفظ</Button>
                </div>
              </div>
              <Field label="الجواب" htmlFor={`a-${faq.id}`}>
                <Textarea id={`a-${faq.id}`} name="answer" rows={2} defaultValue={faq.answer} required />
              </Field>
              <div className="flex flex-wrap items-end gap-3">
                <div className="w-28 space-y-1.5">
                  <label className="text-xs text-muted-foreground" htmlFor={`s-${faq.id}`}>الترتيب</label>
                  <Input id={`s-${faq.id}`} name="position" defaultValue={faq.position} inputMode="numeric" />
                </div>
                <div className="w-36 space-y-1.5">
                  <label className="text-xs text-muted-foreground" htmlFor={`sc-${faq.id}`}>القسم</label>
                  <Input id={`sc-${faq.id}`} name="scope" defaultValue={faq.scope} />
                </div>
                <Button type="submit" variant="ghost" size="sm" className="text-destructive hover:text-destructive" formAction={deleteFaqAction}>
                  <Trash2 className="size-4" />
                  حذف
                </Button>
              </div>
            </form>
          ))}
        </div>

        <form action={saveFaqAction} className="space-y-3 rounded-xl border border-dashed bg-muted/20 p-4">
          <p className="text-sm font-medium">إضافة سؤال جديد</p>
          <div className="grid gap-3 sm:grid-cols-2">
            <Field label="السؤال" htmlFor="new-question">
              <Input id="new-question" name="question" required />
            </Field>
            <Field label="الجواب" htmlFor="new-answer">
              <Input id="new-answer" name="answer" required />
            </Field>
          </div>
          <div className="flex flex-wrap items-end gap-3">
            <div className="w-28 space-y-1.5">
              <label className="text-xs text-muted-foreground" htmlFor="new-position">الترتيب</label>
              <Input id="new-position" name="position" defaultValue={faqs.length} inputMode="numeric" />
            </div>
            <div className="w-36 space-y-1.5">
              <label className="text-xs text-muted-foreground" htmlFor="new-scope">القسم</label>
              <Input id="new-scope" name="scope" defaultValue="general" />
            </div>
            <Button type="submit" variant="outline" size="sm">إضافة</Button>
          </div>
        </form>
      </section>
    </div>
  );
}
