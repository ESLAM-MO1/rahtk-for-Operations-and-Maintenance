"use client";

import { useActionState } from "react";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Field } from "@/components/forms/field";
import { resetPassword, type AuthState } from "@/modules/auth/actions";

const initial: AuthState = { ok: false };

export function ResetPasswordForm({ token }: { token: string }) {
  const [state, action, pending] = useActionState(resetPassword, initial);

  return (
    <form action={action} className="space-y-5">
      <input type="hidden" name="token" value={token} />
      <Field label="كلمة المرور الجديدة" htmlFor="new-password" hint="6 أحرف على الأقل">
        <Input id="new-password" name="password" type="password" required minLength={6} autoComplete="new-password" />
      </Field>
      {state.message ? (
        <p className="border-s-2 border-destructive bg-destructive/5 px-3 py-2 text-sm text-destructive">{state.message}</p>
      ) : null}
      <Button type="submit" className="w-full" disabled={pending || !token}>
        {pending ? "جاري الحفظ..." : "تعيين كلمة المرور"}
      </Button>
      {!token ? <p className="text-center text-xs text-destructive">الرابط غير كامل — اطلب رابطاً جديداً.</p> : null}
    </form>
  );
}
