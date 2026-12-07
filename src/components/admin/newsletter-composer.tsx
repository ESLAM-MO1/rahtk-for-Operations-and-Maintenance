"use client";

import { useActionState, useState } from "react";
import { Send } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Textarea } from "@/components/ui/textarea";
import { Field, selectClass } from "@/components/forms/field";
import { sendNewsletterAction, type SendState } from "@/modules/newsletter/send-action";

const initial: SendState = { ok: false };

export function NewsletterComposer({ count }: { count: number }) {
  const [state, action, pending] = useActionState(sendNewsletterAction, initial);
  const [frequency, setFrequency] = useState("once");

  return (
    <form action={action} className="space-y-4 rounded-xl border border-border bg-card p-5">
      <div>
        <h2 className="text-lg font-bold">إرسال نشرة جديدة</h2>
        <p className="mt-1 text-xs text-muted-foreground">ستُرسل الرسالة إلى {count} مشترك نشط.</p>
      </div>
      <Field label="عنوان النشرة" htmlFor="subject" required>
        <Input id="subject" name="subject" required placeholder="مثال: عروض الصيف على منتجات النظافة" />
      </Field>
      <Field label="محتوى النشرة" htmlFor="body" required hint="اكتب كل سطر في سطر مستقل">
        <Textarea id="body" name="body" required rows={6} placeholder="اكتب محتوى الرسالة هنا..." />
      </Field>

      <div className="grid gap-4 sm:grid-cols-3">
        <Field label="التكرار" htmlFor="frequency">
          <select
            id="frequency"
            name="frequency"
            className={selectClass}
            value={frequency}
            onChange={(event) => setFrequency(event.target.value)}
          >
            <option value="once">مرة واحدة (إرسال فوري)</option>
            <option value="weekly">أسبوعي</option>
            <option value="monthly">شهري</option>
          </select>
        </Field>

        {frequency !== "once" ? (
          <>
            <Field
              label={frequency === "weekly" ? "يوم الإرسال" : "يوم الشهر"}
              htmlFor="day"
              hint={frequency === "weekly" ? "0 = الأحد، 6 = الجمعة" : "من 1 إلى 31"}
            >
              <Input
                id="day"
                name="day"
                type="number"
                min={frequency === "weekly" ? 0 : 1}
                max={frequency === "weekly" ? 6 : 31}
                defaultValue={frequency === "weekly" ? 0 : 1}
                required
              />
            </Field>
            <Field label="الوقت" htmlFor="time">
              <Input id="time" name="time" type="time" defaultValue="09:00" required />
            </Field>
          </>
        ) : null}
      </div>

      {state.message ? (
        <p className={`border-s-2 px-3 py-2 text-sm ${state.ok ? "border-primary bg-primary/5 text-primary" : "border-destructive bg-destructive/5 text-destructive"}`}>
          {state.message}
        </p>
      ) : null}
      <Button type="submit" disabled={pending || count === 0}>
        <Send className="size-4" />
        {pending ? "جاري الحفظ/الإرسال..." : frequency === "once" ? "إرسال النشرة الآن" : "حفظ النشرة الدورية"}
      </Button>
    </form>
  );
}
