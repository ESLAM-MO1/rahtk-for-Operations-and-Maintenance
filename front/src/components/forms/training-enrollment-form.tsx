"use client";

import { useActionState } from "react";
import { CheckCircle2, Send } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Textarea } from "@/components/ui/textarea";
import { Field, selectClass } from "@/components/forms/field";
import { PhoneField } from "@/components/forms/phone-field";
import { NationalAddressFields } from "@/components/forms/national-address-fields";
import {
  submitTrainingEnrollment,
  type EnrollmentState,
} from "@/modules/training/actions";

const initial: EnrollmentState = { ok: false };

export function TrainingEnrollmentForm({
  courses,
  selectedCourseId = "",
}: {
  courses: { id: string; title: string }[];
  selectedCourseId?: string;
}) {
  const [state, action, pending] = useActionState(submitTrainingEnrollment, initial);

  if (state.ok) {
    return (
      <div className="border border-primary/25 bg-primary/5 p-8 text-center">
        <CheckCircle2 className="mx-auto size-12 text-primary" strokeWidth={1.4} />
        <p className="mt-4 text-lg font-bold">تم تسجيلك بنجاح</p>
        <p className="mt-2 text-sm text-muted-foreground">{state.message}</p>
        {state.number ? (
          <p className="mt-4 inline-block rounded-lg bg-card px-4 py-2 text-sm font-bold text-primary" dir="ltr">
            {state.number}
          </p>
        ) : null}
        <Button className="mt-6" variant="outline" onClick={() => window.location.reload()}>
          تسجيل في دورة أخرى
        </Button>
      </div>
    );
  }

  return (
    <form id="enroll" action={action} className="space-y-6">
      <fieldset className="space-y-4">
        <legend className="text-sm font-bold text-primary">أولاً: بيانات المتدرب</legend>
        <div className="grid gap-4 sm:grid-cols-2">
          <Field label="الدورة" htmlFor="courseId" required>
            <select id="courseId" name="courseId" className={selectClass} defaultValue={selectedCourseId} required>
              <option value="">اختر الدورة</option>
              {courses.map((course) => (
                <option key={course.id} value={course.id}>
                  {course.title}
                </option>
              ))}
            </select>
          </Field>
          <Field label="الاسم الكامل" htmlFor="traineeName" required>
            <Input id="traineeName" name="fullName" required placeholder="الاسم كما في الهوية" />
          </Field>
          <Field label="البريد الإلكتروني" htmlFor="traineeEmail" required>
            <Input id="traineeEmail" name="email" type="email" required dir="ltr" placeholder="name@example.com" />
          </Field>
          <PhoneField id="traineePhone" name="phone" />
          <Field label="الجهة / المنشأة" htmlFor="organization" hint="اختياري" className="sm:col-span-2">
            <Input id="organization" name="organization" placeholder="اسم المنشأة أو جهة العمل" />
          </Field>
        </div>
      </fieldset>

      <NationalAddressFields title="العنوان الوطني" />

      <Field label="ملاحظات" htmlFor="trainingNotes" hint="اختياري">
        <Textarea id="trainingNotes" name="notes" rows={3} placeholder="أي تفاصيل تساعدنا في تنظيم الدورة" />
      </Field>

      {!state.ok && state.message ? (
        <p className="border-s-2 border-destructive bg-destructive/5 px-3 py-2 text-sm text-destructive">
          {state.message}
        </p>
      ) : null}

      <Button type="submit" size="lg" disabled={pending}>
        <Send className="size-4" />
        {pending ? "جاري التسجيل..." : "تأكيد التسجيل"}
      </Button>
    </form>
  );
}
