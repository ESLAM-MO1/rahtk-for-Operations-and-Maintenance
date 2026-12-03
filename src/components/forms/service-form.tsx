"use client";

import { useActionState } from "react";
import { CalendarCheck, CheckCircle2 } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Textarea } from "@/components/ui/textarea";
import { Field, selectClass } from "@/components/forms/field";
import { submitServiceRequest, type FormState } from "@/modules/requests/actions";
import { PLACE_LABELS, PLACE_TYPES, SERVICE_LABELS, SERVICE_KINDS } from "@/lib/options";
import { PhoneField } from "@/components/forms/phone-field";

const initial: FormState = { ok: false };

export function ServiceForm({ defaultKind }: { defaultKind?: string }) {
  const [state, action, pending] = useActionState(submitServiceRequest, initial);

  if (state.ok) {
    return (
      <div className="border bg-secondary/40 p-6 text-center">
        <CheckCircle2 className="mx-auto size-10 text-foreground/60" strokeWidth={1.4} />
        <p className="mt-3 font-medium">تم إرسال طلب الخدمة</p>
        <p className="mt-1 text-sm text-muted-foreground">{state.message}</p>
        <Button className="mt-5" variant="outline" onClick={() => window.location.reload()}>
          طلب خدمة أخرى
        </Button>
      </div>
    );
  }

  return (
    <form action={action} className="space-y-4">
      <div className="grid gap-4 sm:grid-cols-2">
        <Field label="نوع الخدمة" htmlFor="kind">
          <select id="kind" name="kind" className={selectClass} defaultValue={defaultKind ?? "cleaning"} required>
            {SERVICE_KINDS.map((kind) => (
              <option key={kind} value={kind}>
                {SERVICE_LABELS[kind]}
              </option>
            ))}
          </select>
        </Field>
        <Field label="نوع المكان" htmlFor="placeType">
          <select id="placeType" name="placeType" className={selectClass} defaultValue="school" required>
            {PLACE_TYPES.map((type) => (
              <option key={type} value={type}>
                {PLACE_LABELS[type]}
              </option>
            ))}
          </select>
        </Field>
      </div>
      <div className="grid gap-4 sm:grid-cols-2">
        <Field label="الاسم" htmlFor="name">
          <Input id="name" name="name" required placeholder="اسمك" />
        </Field>
        <PhoneField id="phone" />
      </div>
      <div className="grid gap-4 sm:grid-cols-2">
        <Field label="المدينة" htmlFor="city">
          <Input id="city" name="city" required defaultValue="الرياض" />
        </Field>
        <Field label="الموعد المفضل" htmlFor="preferredAt" hint="اختياري">
          <Input id="preferredAt" name="preferredAt" type="datetime-local" />
        </Field>
      </div>
      <Field label="تفاصيل إضافية" htmlFor="note" hint="اختياري">
        <Textarea id="note" name="note" rows={3} placeholder="مساحة المكان، عدد الأدوار، ملاحظات..." />
      </Field>
      {state.message ? (
        <p className="border-s-2 border-destructive bg-destructive/5 px-3 py-2 text-sm text-destructive">{state.message}</p>
      ) : null}
      <Button type="submit" size="lg" disabled={pending} className="w-full sm:w-auto">
        <CalendarCheck className="size-4" />
        {pending ? "جاري الإرسال..." : "احجز الخدمة"}
      </Button>
    </form>
  );
}
