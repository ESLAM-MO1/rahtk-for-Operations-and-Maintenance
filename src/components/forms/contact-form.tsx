"use client";

import { useActionState } from "react";
import { CheckCircle2, Send } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Textarea } from "@/components/ui/textarea";
import { Field } from "@/components/forms/field";
import { PhoneField } from "@/components/forms/phone-field";
import { submitContact, type FormState } from "@/modules/requests/actions";

const initial: FormState = { ok: false };

export function ContactForm() {
  const [state, action, pending] = useActionState(submitContact, initial);

  if (state.ok) {
    return (
      <div className="border bg-secondary/40 p-6 text-center">
        <CheckCircle2 className="mx-auto size-10 text-foreground/60" strokeWidth={1.4} />
        <p className="mt-3 font-medium">وصلت رسالتك</p>
        <p className="mt-1 text-sm text-muted-foreground">{state.message}</p>
        <Button className="mt-5" variant="outline" onClick={() => window.location.reload()}>
          إرسال رسالة أخرى
        </Button>
      </div>
    );
  }

  return (
    <form action={action} className="space-y-4">
      <div className="grid gap-4 sm:grid-cols-2">
        <Field label="الاسم" htmlFor="name">
          <Input id="name" name="name" required />
        </Field>
        <PhoneField id="phone" />
      </div>
      <Field label="البريد الإلكتروني" htmlFor="email" hint="اختياري">
        <Input id="email" name="email" type="email" />
      </Field>
      <Field label="رسالتك" htmlFor="message">
        <Textarea id="message" name="message" rows={5} required />
      </Field>
      {state.message ? (
        <p className="border-s-2 border-destructive bg-destructive/5 px-3 py-2 text-sm text-destructive">{state.message}</p>
      ) : null}
      <Button type="submit" disabled={pending}>
        <Send className="size-4" />
        {pending ? "جاري الإرسال..." : "أرسل الرسالة"}
      </Button>
    </form>
  );
}
