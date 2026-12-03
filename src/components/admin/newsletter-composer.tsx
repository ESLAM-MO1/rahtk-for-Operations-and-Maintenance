"use client";

import { useActionState } from "react";
import { Send } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Textarea } from "@/components/ui/textarea";
import { Field } from "@/components/forms/field";
import { sendNewsletterAction, type SendState } from "@/modules/newsletter/send-action";

const initial: SendState = { ok: false };

export function NewsletterComposer({ count }: { count: number }) {
  const [state, action, pending] = useActionState(sendNewsletterAction, initial);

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
      {state.message ? (
        <p className={`border-s-2 px-3 py-2 text-sm ${state.ok ? "border-primary bg-primary/5 text-primary" : "border-destructive bg-destructive/5 text-destructive"}`}>
          {state.message}
        </p>
      ) : null}
      <Button type="submit" disabled={pending || count === 0}>
        <Send className="size-4" />
        {pending ? "جاري الإرسال..." : "إرسال النشرة"}
      </Button>
    </form>
  );
}
