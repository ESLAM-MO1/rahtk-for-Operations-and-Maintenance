"use client";

import { useActionState } from "react";
import Link from "next/link";
import { CheckCircle2 } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Field } from "@/components/forms/field";
import { requestPasswordReset, type AuthState } from "@/modules/auth/actions";

const initial: AuthState = { ok: false };

export function ForgotPasswordForm() {
  const [state, action, pending] = useActionState(requestPasswordReset, initial);

  if (state.ok) {
    return (
      <div className="space-y-5 text-center">
        <CheckCircle2 className="mx-auto size-10 text-primary" strokeWidth={1.5} />
        <p className="text-sm leading-7 text-foreground/80">{state.message}</p>
        <Button render={<Link href="/account" />}>العودة لتسجيل الدخول</Button>
      </div>
    );
  }

  return (
    <form action={action} className="space-y-5">
      <Field label="البريد الإلكتروني" htmlFor="reset-email" hint="نرسل لك رابط إعادة التعيين على بريدك">
        <Input id="reset-email" name="email" type="email" dir="ltr" required autoComplete="email" placeholder="name@example.com" />
      </Field>
      {state.message ? (
        <p className="border-s-2 border-destructive bg-destructive/5 px-3 py-2 text-sm text-destructive">{state.message}</p>
      ) : null}
      <Button type="submit" className="w-full" disabled={pending}>
        {pending ? "جاري الإرسال..." : "أرسل رابط إعادة التعيين"}
      </Button>
      <p className="text-center text-xs">
        <Link href="/account" className="text-primary underline underline-offset-4">
          العودة لتسجيل الدخول
        </Link>
      </p>
    </form>
  );
}
