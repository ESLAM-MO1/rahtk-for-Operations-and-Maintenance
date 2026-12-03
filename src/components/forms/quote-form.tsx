"use client";

import { useActionState, useState } from "react";
import { CheckCircle2, ChevronDown, Send } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Textarea } from "@/components/ui/textarea";
import { Field, selectClass } from "@/components/forms/field";
import { submitQuote, type FormState } from "@/modules/requests/actions";
import {
  CONTRACT_DURATIONS,
  ENTITY_LABELS,
  ENTITY_TYPES,
  GOVERNMENT_ENTITIES,
  type EntityType,
} from "@/lib/labels";
import { PhoneField } from "@/components/forms/phone-field";

const initial: FormState = { ok: false };

export function QuoteForm() {
  const [state, action, pending] = useActionState(submitQuote, initial);
  const [entityType, setEntityType] = useState<EntityType>("company");
  const [governmentEntity, setGovernmentEntity] = useState<string>("");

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

  const isGovernment = entityType === "government";

  return (
    <form action={action} className="space-y-6">
      {/* ── بيانات التواصل ─────────────────────────────────────────── */}
      <fieldset className="space-y-4">
        <legend className="mb-1 text-sm font-bold text-primary">بيانات التواصل</legend>
        <div className="grid gap-4 sm:grid-cols-2">
          <Field label="الاسم الكامل / اسم المنشأة" htmlFor="contactName">
            <Input id="contactName" name="contactName" required placeholder="اسمك أو اسم المسؤول" />
          </Field>
          <PhoneField id="phone" />
        </div>
        <div className="grid gap-4 sm:grid-cols-2">
          <Field label="البريد الإلكتروني" htmlFor="email" hint="نرسل عليه العقد والتفاصيل">
            <Input id="email" name="email" type="email" placeholder="name@example.com" dir="ltr" />
          </Field>
          <Field label="المدينة" htmlFor="city">
            <Input id="city" name="city" placeholder="الرياض" />
          </Field>
        </div>
      </fieldset>

      {/* ── نوع الجهة ──────────────────────────────────────────────── */}
      <fieldset className="space-y-4">
        <legend className="mb-1 text-sm font-bold text-primary">نوع الجهة</legend>
        <div className="grid gap-2 sm:grid-cols-3">
          {ENTITY_TYPES.map((type) => {
            const active = entityType === type;
            return (
              <label
                key={type}
                className={`flex cursor-pointer items-center justify-center rounded-lg border px-3 py-2.5 text-sm transition-colors ${
                  active
                    ? "border-primary bg-primary text-primary-foreground"
                    : "border-border bg-card hover:border-primary/50 hover:bg-secondary/50"
                }`}
              >
                <input
                  type="radio"
                  name="placeType"
                  value={type}
                  checked={active}
                  onChange={() => {
                    setEntityType(type);
                    if (type !== "government") setGovernmentEntity("");
                  }}
                  className="sr-only"
                />
                {ENTITY_LABELS[type]}
              </label>
            );
          })}
        </div>

        {/* خيارات الجهة الحكومية */}
        {isGovernment ? (
          <div className="space-y-3 rounded-lg border border-primary/30 bg-primary/5 p-4">
            <p className="text-sm font-semibold text-primary">اختر الجهة الحكومية</p>
            <div className="flex flex-wrap gap-2">
              {GOVERNMENT_ENTITIES.map((entity) => {
                const active = governmentEntity === entity;
                return (
                  <label
                    key={entity}
                    className={`flex cursor-pointer items-center gap-1.5 rounded-full border px-3 py-1.5 text-xs transition-colors ${
                      active
                        ? "border-primary bg-primary text-primary-foreground"
                        : "border-border bg-card hover:border-primary/50"
                    }`}
                  >
                    <input
                      type="radio"
                      name="governmentEntity"
                      value={entity}
                      checked={active}
                      onChange={() => setGovernmentEntity(entity)}
                      className="sr-only"
                    />
                    {entity}
                  </label>
                );
              })}
            </div>
            <Field label="ذكر مسمى الجهة" htmlFor="entityName" hint="مثال: مركز شرطة الملز">
              <Input
                id="entityName"
                name="entityName"
                placeholder={governmentEntity ? `${governmentEntity} — ` : "اكتب مسمى الجهة بالتفصيل"}
              />
            </Field>
          </div>
        ) : (
          <Field label="اسم الجهة" htmlFor="company" hint="اختياري">
            <Input id="company" name="company" placeholder="مدرسة، فندق، شركة..." />
          </Field>
        )}

        <div className="grid gap-4 sm:grid-cols-2">
          <Field label="رقم الهوية / السجل التجاري" htmlFor="crNumber" hint="اختياري">
            <Input id="crNumber" name="crNumber" placeholder="1012345678" dir="ltr" />
          </Field>
          <Field label="العنوان" htmlFor="address" hint="اختياري">
            <Input id="address" name="address" placeholder="الحي، الشارع، رقم المبنى" />
          </Field>
        </div>
      </fieldset>

      {/* ── تفاصيل الطلب ───────────────────────────────────────────── */}
      <fieldset className="space-y-4">
        <legend className="mb-1 text-sm font-bold text-primary">تفاصيل الطلب</legend>
        <div className="grid gap-4 sm:grid-cols-2">
          <Field label="مدة العقد" htmlFor="duration">
            <select id="duration" name="duration" className={selectClass} defaultValue="12m">
              {CONTRACT_DURATIONS.map((item) => (
                <option key={item.value} value={item.value}>
                  {item.label}
                </option>
              ))}
            </select>
          </Field>
          <Field label="نوع الخدمة المطلوبة" htmlFor="serviceType" hint="اختياري">
            <select id="serviceType" name="serviceType" className={selectClass} defaultValue="maintenance">
              <option value="maintenance">تشغيل وصيانة</option>
              <option value="supply">توريد منتجات نظافة</option>
              <option value="general">تنظيف عام</option>
              <option value="special">تنظيف خاص</option>
              <option value="both">تنظيف عام + خاص</option>
              <option value="all">الكل</option>
              <option value="other">أخرى</option>
            </select>
          </Field>
        </div>
        <Field label="المنتجات والكميات المطلوبة" htmlFor="note" hint="كل ما كتبت تفاصيل أوضح كان العرض أدق">
          <Textarea
            id="note"
            name="note"
            rows={5}
            placeholder="مثال: صابون سائل 5 لتر × 20 كرتون، معقم أرضيات × 15 كرتون..."
          />
        </Field>
      </fieldset>

      {!state.ok && state.message ? (
        <p className="border-s-2 border-destructive bg-destructive/5 px-3 py-2 text-sm text-destructive">{state.message}</p>
      ) : null}

      <Button type="submit" size="lg" disabled={pending} className="w-full sm:w-auto">
        <Send className="size-4" />
        {pending ? "جاري الإرسال..." : "أرسل طلب عرض السعر"}
      </Button>

      <p className="flex items-start gap-2 text-xs leading-6 text-muted-foreground">
        <ChevronDown className="mt-0.5 size-3.5 shrink-0" />
        بإرسال الطلب توافق على تواصل فريق راحتك معك لتأكيد التفاصيل، ويمكنك مراجعة عقد الاتفاقية قبل التوقيع.
      </p>
    </form>
  );
}
