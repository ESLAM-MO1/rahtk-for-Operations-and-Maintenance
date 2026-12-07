"use client";

import { useActionState, useState } from "react";
import { Send } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Textarea } from "@/components/ui/textarea";
import { Field, selectClass } from "@/components/forms/field";
import { sendCustomerMessageAction, type MessageState } from "@/modules/messages/actions";

const initial: MessageState = { ok: false };

type Customer = { id: string; name: string; email: string; phone: string | null };

export function CustomerMessageComposer({ customers }: { customers: Customer[] }) {
  const [state, action, pending] = useActionState(sendCustomerMessageAction, initial);
  const [audience, setAudience] = useState("all");
  const [channel, setChannel] = useState("email");

  return (
    <form action={action} className="space-y-4 rounded-xl border border-border bg-card p-5">
      <div>
        <h2 className="text-lg font-bold">إرسال رسالة للعملاء</h2>
        <p className="mt-1 text-xs text-muted-foreground">أرسل رسالة نصية أو بريداً إلكترونياً لعميل واحد أو لكل العملاء.</p>
      </div>

      <div className="grid gap-4 sm:grid-cols-2">
        <Field label="المستلمون" htmlFor="audience">
          <select
            id="audience"
            name="audience"
            className={selectClass}
            value={audience}
            onChange={(event) => setAudience(event.target.value)}
          >
            <option value="all">كل العملاء</option>
            <option value="one">عميل محدد</option>
          </select>
        </Field>

        <Field label="طريقة الإرسال" htmlFor="channel">
          <select
            id="channel"
            name="channel"
            className={selectClass}
            value={channel}
            onChange={(event) => setChannel(event.target.value)}
          >
            <option value="email">بريد إلكتروني</option>
            <option value="sms">رسالة نصية SMS</option>
          </select>
        </Field>
      </div>

      {audience === "one" ? (
        <Field label="العميل" htmlFor="customerId">
          <select id="customerId" name="customerId" className={selectClass} required>
            <option value="">اختر العميل</option>
            {customers.map((customer) => (
              <option key={customer.id} value={customer.id}>
                {customer.name} — {channel === "email" ? customer.email : customer.phone ?? "لا يوجد جوال"}
              </option>
            ))}
          </select>
        </Field>
      ) : null}

      <Field label="عنوان الرسالة" htmlFor="subject" required>
        <Input id="subject" name="subject" required placeholder="مثال: عرض خاص لعملاء راحتك" />
      </Field>
      <Field label="محتوى الرسالة" htmlFor="body" required hint="اكتب كل سطر في سطر مستقل">
        <Textarea id="body" name="body" required rows={6} placeholder="اكتب نص الرسالة هنا..." />
      </Field>

      {state.message ? (
        <p className={`border-s-2 px-3 py-2 text-sm ${state.ok ? "border-primary bg-primary/5 text-primary" : "border-destructive bg-destructive/5 text-destructive"}`}>
          {state.message}
        </p>
      ) : null}

      <Button type="submit" disabled={pending || customers.length === 0}>
        <Send className="size-4" />
        {pending ? "جاري الإرسال..." : "إرسال الرسالة"}
      </Button>
    </form>
  );
}
