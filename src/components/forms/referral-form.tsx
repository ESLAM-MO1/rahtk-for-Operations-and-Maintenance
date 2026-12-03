"use client";

import { useActionState, useState } from "react";
import { CheckCircle2, Plus, Send, Trash2, UserPlus } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Textarea } from "@/components/ui/textarea";
import { Field, selectClass } from "@/components/forms/field";
import { submitReferral, type ReferralState } from "@/modules/referrals/actions";
import { PhoneField } from "@/components/forms/phone-field";
import {
  REFERRAL_AREAS,
  REFERRAL_HOUSING_TYPES,
  REFERRAL_SERVICES,
} from "@/lib/labels";

const initial: ReferralState = { ok: false };

type ClientDraft = {
  key: number;
  clientName: string;
  clientPhone: string;
  phoneLocal: string;
  area: string;
  district: string;
  workplace: string;
  familySize: string;
  housingType: string;
  services: string[];
  note: string;
};

function blankClient(key: number): ClientDraft {
  return {
    key,
    clientName: "",
    clientPhone: "",
    phoneLocal: "",
    area: "الرياض",
    district: "",
    workplace: "",
    familySize: "",
    housingType: "شقة",
    services: [],
    note: "",
  };
}

export function ReferralForm() {
  const [state, action, pending] = useActionState(submitReferral, initial);
  const [clients, setClients] = useState<ClientDraft[]>([blankClient(1)]);
  const [nextKey, setNextKey] = useState(2);

  if (state.ok) {
    return (
      <div className="border border-primary/25 bg-primary/5 p-8 text-center">
        <CheckCircle2 className="mx-auto size-12 text-primary" strokeWidth={1.4} />
        <p className="mt-4 text-lg font-bold">شكراً لك، تم استلام ترشيحك بنجاح</p>
        <p className="mt-2 text-sm text-muted-foreground">{state.message}</p>
        {state.number ? (
          <p className="mt-4 inline-block rounded-lg bg-card px-4 py-2 text-sm font-bold text-primary" dir="ltr">
            {state.number}
          </p>
        ) : null}
        <Button className="mt-6" variant="outline" onClick={() => window.location.reload()}>
          ترشيح عميل آخر
        </Button>
      </div>
    );
  }

  function updateClient(key: number, patch: Partial<ClientDraft>) {
    setClients((prev) => prev.map((client) => (client.key === key ? { ...client, ...patch } : client)));
  }

  function toggleService(key: number, service: string) {
    setClients((prev) =>
      prev.map((client) =>
        client.key === key
          ? {
              ...client,
              services: client.services.includes(service)
                ? client.services.filter((item) => item !== service)
                : [...client.services, service],
            }
          : client,
      ),
    );
  }

  function addClient() {
    setClients((prev) => [...prev, blankClient(nextKey)]);
    setNextKey((value) => value + 1);
  }

  function removeClient(key: number) {
    setClients((prev) => (prev.length === 1 ? prev : prev.filter((client) => client.key !== key)));
  }

  return (
    <form action={action} className="space-y-8">
      {/* ── القسم الأول: بيانات المرشح ─────────────────────────── */}
      <fieldset className="space-y-4">
        <legend className="flex items-center gap-2 text-sm font-bold text-primary">
          <UserPlus className="size-4" strokeWidth={2} />
          أولاً: بيانات المرشح
        </legend>
        <div className="grid gap-4 sm:grid-cols-2">
          <Field label="اسم المرشح" htmlFor="referrerName" required>
            <Input id="referrerName" name="referrerName" required placeholder="اسمك" />
          </Field>
          <PhoneField id="referrerPhone" name="referrerPhone" />
        </div>
        <Field label="البريد الإلكتروني" htmlFor="referrerEmail" hint="اختياري">
          <Input id="referrerEmail" name="referrerEmail" type="email" placeholder="name@example.com" dir="ltr" />
        </Field>
      </fieldset>

      {/* ── القسم الثاني: العملاء المرشحون ─────────────────────── */}
      <fieldset className="space-y-4">
        <legend className="flex items-center gap-2 text-sm font-bold text-primary">
          <Plus className="size-4" strokeWidth={2} />
          ثانياً: بيانات العميل المرشح
        </legend>

        <div className="space-y-5">
          {clients.map((client, index) => (
            <div key={client.key} className="rounded-xl border border-border bg-secondary/25 p-4 sm:p-5">
              <div className="mb-4 flex items-center justify-between">
                <p className="text-sm font-bold">
                  العميل المرشح <span className="text-primary">{index + 1}</span>
                </p>
                {clients.length > 1 ? (
                  <Button
                    type="button"
                    size="sm"
                    variant="ghost"
                    onClick={() => removeClient(client.key)}
                    aria-label="حذف العميل"
                  >
                    <Trash2 className="size-4 text-destructive" />
                  </Button>
                ) : null}
              </div>

              {/* The client payload travels as one JSON value per client. */}
              <input
                type="hidden"
                name="client"
                value={JSON.stringify({
                  clientName: client.clientName,
                  clientPhone: client.clientPhone || client.phoneLocal,
                  area: client.area,
                  district: client.district,
                  workplace: client.workplace,
                  familySize: client.familySize ? Number(client.familySize) : undefined,
                  housingType: client.housingType,
                  services: client.services,
                  note: client.note,
                })}
              />

              <div className="grid gap-4 sm:grid-cols-2">
                <Field label="الاسم" htmlFor={`clientName-${client.key}`} required>
                  <Input
                    id={`clientName-${client.key}`}
                    value={client.clientName}
                    onChange={(event) => updateClient(client.key, { clientName: event.target.value })}
                    required
                    placeholder="اسم العميل المرشح"
                  />
                </Field>
                <Field label="رقم التواصل" htmlFor={`clientPhone-${client.key}`} required>
                  <Input
                    id={`clientPhone-${client.key}`}
                    value={client.clientPhone}
                    onChange={(event) => updateClient(client.key, { clientPhone: event.target.value })}
                    required
                    inputMode="numeric"
                    placeholder="05xxxxxxxx"
                    dir="ltr"
                  />
                </Field>
                <Field label="المنطقة" htmlFor={`area-${client.key}`} required>
                  <select
                    id={`area-${client.key}`}
                    value={client.area}
                    onChange={(event) => updateClient(client.key, { area: event.target.value })}
                    className={selectClass}
                    required
                  >
                    {REFERRAL_AREAS.map((area) => (
                      <option key={area} value={area}>
                        {area}
                      </option>
                    ))}
                  </select>
                </Field>
                <Field label="الحي" htmlFor={`district-${client.key}`} required>
                  <Input
                    id={`district-${client.key}`}
                    value={client.district}
                    onChange={(event) => updateClient(client.key, { district: event.target.value })}
                    required
                    placeholder="اسم الحي"
                  />
                </Field>
                <Field label="جهة العمل" htmlFor={`workplace-${client.key}`} hint="اختياري">
                  <Input
                    id={`workplace-${client.key}`}
                    value={client.workplace}
                    onChange={(event) => updateClient(client.key, { workplace: event.target.value })}
                    placeholder="اسم جهة العمل"
                  />
                </Field>
                <Field label="عدد أفراد العائلة" htmlFor={`familySize-${client.key}`} hint="اختياري">
                  <Input
                    id={`familySize-${client.key}`}
                    value={client.familySize}
                    onChange={(event) => updateClient(client.key, { familySize: event.target.value })}
                    inputMode="numeric"
                    placeholder="5"
                    dir="ltr"
                  />
                </Field>
                <Field label="نوع السكن" htmlFor={`housingType-${client.key}`} required>
                  <select
                    id={`housingType-${client.key}`}
                    value={client.housingType}
                    onChange={(event) => updateClient(client.key, { housingType: event.target.value })}
                    className={selectClass}
                    required
                  >
                    {REFERRAL_HOUSING_TYPES.map((type) => (
                      <option key={type} value={type}>
                        {type}
                      </option>
                    ))}
                  </select>
                </Field>
              </div>

              <div className="mt-4 space-y-2">
                <p className="text-sm font-medium">نوع الخدمة اللي يحتاجها</p>
                <div className="flex flex-wrap gap-2">
                  {REFERRAL_SERVICES.map((service) => {
                    const active = client.services.includes(service);
                    return (
                      <label
                        key={service}
                        className={`flex cursor-pointer items-center rounded-full border px-3 py-1.5 text-xs transition-colors ${
                          active
                            ? "border-primary bg-primary text-primary-foreground"
                            : "border-border bg-card hover:border-primary/50"
                        }`}
                      >
                        <input
                          type="checkbox"
                          checked={active}
                          onChange={() => toggleService(client.key, service)}
                          className="sr-only"
                        />
                        {service}
                      </label>
                    );
                  })}
                </div>
              </div>

              <div className="mt-4">
                <Field label="ملاحظة" htmlFor={`note-${client.key}`} hint="اختياري">
                  <Textarea
                    id={`note-${client.key}`}
                    value={client.note}
                    onChange={(event) => updateClient(client.key, { note: event.target.value })}
                    rows={2}
                    placeholder="أي تفاصيل إضافية تساعدنا في التواصل"
                  />
                </Field>
              </div>
            </div>
          ))}
        </div>

        <Button type="button" variant="outline" onClick={addClient}>
          <Plus className="size-4" />
          أضف عميل آخر
        </Button>
      </fieldset>

      {/* ── القسم الثالث: الإرسال ──────────────────────────────── */}
      <fieldset className="space-y-4 rounded-xl border border-primary/25 bg-primary/5 p-5">
        <legend className="text-sm font-bold text-primary">ثالثاً: الإرسال</legend>
        <label className="flex cursor-pointer items-start gap-3 text-sm leading-7">
          <input
            type="checkbox"
            name="consent"
            required
            className="mt-1 size-4 shrink-0 accent-[#0d5138]"
          />
          <span>
            أقر بأن البيانات المدخلة صحيحة حسب علمي، وأوافق على أن تتواصل معهم شركة راحتك للتشغيل والصيانة
            لعرض خدماتها.
          </span>
        </label>

        {!state.ok && state.message ? (
          <p className="border-s-2 border-destructive bg-destructive/5 px-3 py-2 text-sm text-destructive">
            {state.message}
          </p>
        ) : null}

        <Button type="submit" size="lg" disabled={pending} className="w-full sm:w-auto">
          <Send className="size-4" />
          {pending ? "جاري الإرسال..." : "إرسال الترشيح"}
        </Button>
      </fieldset>
    </form>
  );
}
