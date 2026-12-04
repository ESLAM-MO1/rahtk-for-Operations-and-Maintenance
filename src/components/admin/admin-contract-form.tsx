"use client";

import { useState } from "react";
import { FileSignature, Send } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Textarea } from "@/components/ui/textarea";
import { Field, selectClass } from "@/components/forms/field";
import { NationalAddressFields } from "@/components/forms/national-address-fields";
import type { NationalAddress } from "@/lib/national-address";
import { saveContractAction } from "@/modules/contracts/actions";
import {
  CONTRACT_DURATIONS,
  CONTRACT_PAYMENT_METHODS,
  CONTRACT_SERVICE_TYPES,
  CONTRACT_SETTLEMENT_METHODS,
  CONTRACT_WARRANTY_OPTIONS,
  ENTITY_LABELS,
  ENTITY_TYPES,
  type EntityType,
} from "@/lib/labels";
import type { ContractData } from "@/lib/contract-template";

export function AdminContractForm({
  quoteId,
  quoteNumber,
  contactName,
  phone,
  email,
  entityType,
  entityName,
  address,
  addressDefaults,
  initial,
}: {
  quoteId: string;
  quoteNumber: string;
  contactName: string;
  phone: string;
  email: string;
  entityType: string;
  entityName: string;
  address: string;
  addressDefaults?: Partial<NationalAddress>;
  initial?: Partial<ContractData>;
}) {
  const [selected, setSelected] = useState<string[]>(initial?.services ?? []);
  const [entity, setEntity] = useState<EntityType>((entityType as EntityType) ?? "company");

  function toggleService(value: string) {
    setSelected((prev) =>
      prev.includes(value) ? prev.filter((item) => item !== value) : [...prev, value],
    );
  }

  return (
    <form action={saveContractAction} className="space-y-6">
      <input type="hidden" name="quoteId" value={quoteId} />

      <div className="rounded-lg border border-primary/25 bg-primary/5 px-4 py-3">
        <p className="text-xs text-muted-foreground">
          نموذج عقد الاتفاقية لعرض السعر <span dir="ltr">{quoteNumber}</span> — عُبّئ البيانات ثم أرسل
          العقد للعميل.
        </p>
      </div>

      {/* ── الطرف الأول ─────────────────────────────────────────── */}
      <fieldset className="space-y-3">
        <legend className="text-sm font-bold text-primary">الطرف الأول — شركة راحتك</legend>
        <div className="grid gap-3 sm:grid-cols-2">
          <Field label="السجل التجاري" htmlFor="firstPartyCr">
            <Input id="firstPartyCr" name="firstPartyCr" defaultValue={initial?.firstPartyCr ?? ""} placeholder="1012345678" dir="ltr" />
          </Field>
          <Field label="البريد الإلكتروني" htmlFor="firstPartyEmail">
            <Input id="firstPartyEmail" name="firstPartyEmail" type="email" defaultValue={initial?.firstPartyEmail ?? "faturatrahatik@gmail.com"} dir="ltr" />
          </Field>
          <Field label="المفوض" htmlFor="firstPartyRep">
            <Input id="firstPartyRep" name="firstPartyRep" defaultValue={initial?.firstPartyRep ?? ""} placeholder="اسم المفوض - الصفة" />
          </Field>
        </div>
        <input
          type="hidden"
          name="firstPartyAddress"
          defaultValue={initial?.firstPartyAddress ?? "الرياض، المملكة العربية السعودية"}
        />
        <NationalAddressFields
          prefix="first-"
          title="العنوان الوطني — الطرف الأول"
          optional
          defaults={{ city: "" }}
        />
      </fieldset>

      {/* ── الطرف الثاني ────────────────────────────────────────── */}
      <fieldset className="space-y-3">
        <legend className="text-sm font-bold text-primary">الطرف الثاني — العميل</legend>
        <div className="grid gap-3 sm:grid-cols-2">
          <Field label="اسم العميل" htmlFor="clientName" required>
            <Input id="clientName" name="clientName" required defaultValue={initial?.clientName ?? contactName} />
          </Field>
          <Field label="نوع الجهة" htmlFor="entityType">
            <select
              id="entityType"
              name="entityType"
              className={selectClass}
              value={entity}
              onChange={(event) => setEntity(event.target.value as EntityType)}
            >
              {ENTITY_TYPES.map((type) => (
                <option key={type} value={type}>
                  {ENTITY_LABELS[type]}
                </option>
              ))}
            </select>
          </Field>
          <Field label="اسم الجهة" htmlFor="entityName">
            <Input id="entityName" name="entityName" defaultValue={initial?.entityName ?? entityName} placeholder="مثال: مركز شرطة الملز" />
          </Field>
          <Field label="رقم الهوية / السجل التجاري" htmlFor="crNumber">
            <Input id="crNumber" name="crNumber" defaultValue={initial?.crNumber ?? ""} dir="ltr" />
          </Field>
          <Field label="رقم الجوال" htmlFor="phone">
            <Input id="phone" name="phone" defaultValue={initial?.phone ?? phone} dir="ltr" />
          </Field>
          <Field label="البريد الإلكتروني (لإرسال العقد)" htmlFor="email" required hint="تُرسل نسخة العقد إلى هذا العنوان، ويظهر إشعار في جرس العميل">
            <Input id="email" name="email" type="email" required defaultValue={initial?.email ?? email} dir="ltr" />
          </Field>
          <Field label="ممثل الجهة" htmlFor="rep">
            <Input id="rep" name="rep" defaultValue={initial?.rep ?? ""} />
          </Field>
        </div>
        <input type="hidden" name="address" defaultValue={initial?.address ?? address} />
        <NationalAddressFields
          title="العنوان الوطني — الطرف الثاني"
          optional
          defaults={addressDefaults}
        />
      </fieldset>

      {/* ── نطاق الخدمات ────────────────────────────────────────── */}
      <fieldset className="space-y-3">
        <legend className="text-sm font-bold text-primary">نطاق الخدمات</legend>
        <div className="flex flex-wrap gap-2">
          {CONTRACT_SERVICE_TYPES.map((item) => {
            const active = selected.includes(item.value);
            return (
              <label
                key={item.value}
                className={`flex cursor-pointer items-center gap-1.5 rounded-full border px-3 py-1.5 text-xs transition-colors ${
                  active
                    ? "border-primary bg-primary text-primary-foreground"
                    : "border-border bg-card hover:border-primary/50"
                }`}
              >
                <input
                  type="checkbox"
                  name="services"
                  value={item.value}
                  checked={active}
                  onChange={() => toggleService(item.value)}
                  className="sr-only"
                />
                {item.label}
              </label>
            );
          })}
        </div>
      </fieldset>

      {/* ── مدة العقد والمقابل المالي ────────────────────────────── */}
      <fieldset className="space-y-3">
        <legend className="text-sm font-bold text-primary">المدة والمقابل المالي</legend>
        <div className="grid gap-3 sm:grid-cols-2">
          <Field label="مدة العقد" htmlFor="duration">
            <select id="duration" name="duration" className={selectClass} defaultValue={initial?.duration ?? "12m"}>
              {CONTRACT_DURATIONS.map((item) => (
                <option key={item.value} value={item.value}>
                  {item.label}
                </option>
              ))}
            </select>
          </Field>
          <Field label="قيمة العقد (ريال)" htmlFor="contractValue">
            <Input id="contractValue" name="contractValue" defaultValue={initial?.contractValue ?? ""} placeholder="0" dir="ltr" />
          </Field>
          <Field label="تاريخ البداية" htmlFor="startDate">
            <Input id="startDate" name="startDate" defaultValue={initial?.startDate ?? ""} placeholder="2026/12/03" dir="ltr" />
          </Field>
          <Field label="تاريخ النهاية" htmlFor="endDate">
            <Input id="endDate" name="endDate" defaultValue={initial?.endDate ?? ""} placeholder="2027/12/03" dir="ltr" />
          </Field>
          <Field label="طريقة الدفع" htmlFor="paymentMethod">
            <select id="paymentMethod" name="paymentMethod" className={selectClass} defaultValue={initial?.paymentMethod ?? "monthly"}>
              {CONTRACT_PAYMENT_METHODS.map((item) => (
                <option key={item.value} value={item.value}>
                  {item.label}
                </option>
              ))}
            </select>
          </Field>
          <Field label="طريقة السداد" htmlFor="settlementMethod">
            <select id="settlementMethod" name="settlementMethod" className={selectClass} defaultValue={initial?.settlementMethod ?? "transfer"}>
              {CONTRACT_SETTLEMENT_METHODS.map((item) => (
                <option key={item.value} value={item.value}>
                  {item.label}
                </option>
              ))}
            </select>
          </Field>
          <Field label="زمن الاستجابة للبلاغات (ساعات)" htmlFor="responseHours">
            <Input id="responseHours" name="responseHours" defaultValue={initial?.responseHours ?? "2"} dir="ltr" />
          </Field>
          <Field label="مدة الضمان (يوم)" htmlFor="warrantyDays">
            <select id="warrantyDays" name="warrantyDays" className={selectClass} defaultValue={initial?.warrantyDays ?? "30"}>
              {CONTRACT_WARRANTY_OPTIONS.map((item) => (
                <option key={item.value} value={item.value}>
                  {item.label}
                </option>
              ))}
            </select>
          </Field>
        </div>
      </fieldset>

      <Field label="ملاحظات إضافية" htmlFor="notes" hint="اختياري — تُضاف في نهاية العقد">
        <Textarea id="notes" name="notes" rows={3} defaultValue={initial?.notes ?? ""} />
      </Field>

      <Button type="submit" size="lg">
        <Send className="size-4" />
        إرسال العقد للعميل
      </Button>
      <p className="flex items-start gap-2 text-xs leading-6 text-muted-foreground">
        <FileSignature className="mt-0.5 size-3.5 shrink-0" />
        عند الإرسال يظهر العقد للعميل في صفحة عرض السعر داخل حسابه، ويستطيع مراجعته والتوقيع عليه إلكترونياً.
      </p>
    </form>
  );
}
