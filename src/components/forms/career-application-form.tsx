"use client";

import { useActionState } from "react";
import { CheckCircle2, FileUp, Send } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Textarea } from "@/components/ui/textarea";
import { Field, selectClass } from "@/components/forms/field";
import { PhoneField } from "@/components/forms/phone-field";
import { NationalAddressFields } from "@/components/forms/national-address-fields";
import {
  submitCareerApplication,
  type ApplicationState,
} from "@/modules/careers/actions";

const initial: ApplicationState = { ok: false };

export function CareerApplicationForm({
  jobs,
  selectedJobId = "",
}: {
  jobs: { id: string; title: string }[];
  selectedJobId?: string;
}) {
  const [state, action, pending] = useActionState(submitCareerApplication, initial);

  if (state.ok) {
    return (
      <div className="border border-primary/25 bg-primary/5 p-8 text-center">
        <CheckCircle2 className="mx-auto size-12 text-primary" strokeWidth={1.4} />
        <p className="mt-4 text-lg font-bold">شكراً لك، تم استلام طلبك</p>
        <p className="mt-2 text-sm text-muted-foreground">{state.message}</p>
        {state.number ? (
          <p className="mt-4 inline-block rounded-lg bg-card px-4 py-2 text-sm font-bold text-primary" dir="ltr">
            {state.number}
          </p>
        ) : null}
        <Button className="mt-6" variant="outline" onClick={() => window.location.reload()}>
          تقديم على وظيفة أخرى
        </Button>
      </div>
    );
  }

  return (
    <form id="apply" action={action} className="space-y-6">
      <fieldset className="space-y-4">
        <legend className="text-sm font-bold text-primary">أولاً: بيانات التقديم</legend>
        <div className="grid gap-4 sm:grid-cols-2">
          <Field label="الوظيفة المتقدم لها" htmlFor="jobId" required>
            <select id="jobId" name="jobId" className={selectClass} defaultValue={selectedJobId} required>
              <option value="">اختر الوظيفة</option>
              {jobs.map((job) => (
                <option key={job.id} value={job.id}>
                  {job.title}
                </option>
              ))}
            </select>
          </Field>
          <Field label="الاسم الكامل" htmlFor="fullName" required>
            <Input id="fullName" name="fullName" required placeholder="الاسم كما في الهوية" />
          </Field>
          <Field label="البريد الإلكتروني" htmlFor="email" required>
            <Input id="email" name="email" type="email" required dir="ltr" placeholder="name@example.com" />
          </Field>
          <PhoneField id="careerPhone" name="phone" />
          <Field label="رقم الهوية / الإقامة" htmlFor="nationalId" hint="اختياري">
            <Input id="nationalId" name="nationalId" dir="ltr" inputMode="numeric" placeholder="1012345678" />
          </Field>
          <Field label="سنوات الخبرة" htmlFor="experienceYears" hint="اختياري">
            <Input id="experienceYears" name="experienceYears" inputMode="numeric" placeholder="3" dir="ltr" />
          </Field>
          <Field label="الراتب المتوقع (ريال)" htmlFor="expectedSalary" hint="اختياري">
            <Input id="expectedSalary" name="expectedSalary" inputMode="numeric" placeholder="6000" dir="ltr" />
          </Field>
          <Field label="تاريخ التوفر" htmlFor="availableFrom" hint="اختياري">
            <Input id="availableFrom" name="availableFrom" type="date" dir="ltr" />
          </Field>
        </div>
      </fieldset>

      <NationalAddressFields title="العنوان الوطني" />

      <fieldset className="space-y-4">
        <legend className="text-sm font-bold text-primary">ثانياً: السيرة الذاتية</legend>
        <Field
          label="ملف السيرة الذاتية"
          htmlFor="cv"
          hint="PDF أو Word (DOC/DOCX) — الحد الأقصى 5 ميجابايت"
          required
        >
          <Input
            id="cv"
            name="cv"
            type="file"
            required
            accept=".pdf,.doc,.docx,application/pdf,application/msword,application/vnd.openxmlformats-officedocument.wordprocessingml.document"
            className="h-auto py-2"
          />
        </Field>
        <Field label="ملاحظات إضافية" htmlFor="notes" hint="اختياري">
          <Textarea id="notes" name="notes" rows={3} placeholder="أي تفاصيل تساعدنا في تقييم طلبك" />
        </Field>
      </fieldset>

      {!state.ok && state.message ? (
        <p className="border-s-2 border-destructive bg-destructive/5 px-3 py-2 text-sm text-destructive">
          {state.message}
        </p>
      ) : null}

      <Button type="submit" size="lg" disabled={pending}>
        {pending ? <FileUp className="size-4 animate-pulse" /> : <Send className="size-4" />}
        {pending ? "جاري الإرسال..." : "إرسال الطلب"}
      </Button>
    </form>
  );
}
