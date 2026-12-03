"use client";

import { useActionState } from "react";
import { CheckCircle2, Send } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Textarea } from "@/components/ui/textarea";
import { Field, selectClass } from "@/components/forms/field";
import { submitQuote, type FormState } from "@/modules/requests/actions";
import { PLACE_LABELS, PLACE_TYPES } from "@/lib/options";
import { PhoneField } from "@/components/forms/phone-field";

const initial: FormState = { ok: false };

export function QuoteForm() {
  const [state, action, pending] = useActionState(submitQuote, initial);

  if (state.ok) {
    return (
      <div className="border bg-secondary/40 p-6 text-center">
        <CheckCircle2 className="mx-auto size-10 text-foreground/60" strokeWidth={1.4} />
        <p className="mt-3 font-medium">تم استلام طلب عرض السعر</p>
        <p className="mt-1 text-sm text-muted-foreground">{state.message}</p>
        <Button className="mt-5" variant="outline" onClick={() => window.location.reload()}>
          طلب عرض آخر
        </Button>
      </div>
    );
  }

  return (
    <form action={action} className="space-y-4">
      <div className="grid gap-4 sm:grid-cols-2">
        <Field label="الاسم" htmlFor="contactName">
          <Input id="contactName" name="contactName" required placeholder="اسمك أو اسم المسؤول" />
        </Field>
        <PhoneField id="phone" />
      </div>
      <div className="grid gap-4 sm:grid-cols-2">
        <Field label="اسم الجهة" htmlFor="company" hint="اختياري">
          <Input id="company" name="company" placeholder="مدرسة، فندق، شركة..." />
        </Field>
        <Field label="نوع الجهة" htmlFor="placeType">
          <select id="placeType" name="placeType" className={selectClass} defaultValue="school" required>
            {PLACE_TYPES.map((type) => (
              <option key={type} value={type}>
                {PLACE_LABELS[type]}
              </option>
            ))}
          </select>
        </Field>
      </div>
      <Field label="المنتجات والكميات المطلوبة" htmlFor="note" hint="كل ما كتبت تفاصيل أوضح كان العرض أدق">
        <Textarea id="note" name="note" rows={5} placeholder="مثال: صابون سائل 5 لتر × 20 كرتون، معقم أرضيات × 15 كرتون..." />
      </Field>
      {!state.ok && state.message ? (
        <p className="border-s-2 border-destructive bg-destructive/5 px-3 py-2 text-sm text-destructive">{state.message}</p>
      ) : null}
      <Button type="submit" size="lg" disabled={pending} className="w-full sm:w-auto">
        <Send className="size-4" />
        {pending ? "جاري الإرسال..." : "أرسل طلب عرض السعر"}
      </Button>
    </form>
  );
}
