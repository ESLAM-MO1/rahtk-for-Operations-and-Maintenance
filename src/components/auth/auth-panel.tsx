"use client";

import { useActionState, useState } from "react";
import Link from "next/link";
import { Button } from "@/components/ui/button";
import { Input } from "@/components/ui/input";
import { Field, selectClass } from "@/components/forms/field";
import { PhoneField } from "@/components/forms/phone-field";
import { loginAction, registerAction, type AuthState } from "@/modules/auth/actions";
import { PLACE_LABELS, PLACE_TYPES } from "@/lib/options";
import { cn } from "@/lib/utils";

const initial: AuthState = { ok: false };

export function AuthPanel() {
  const [tab, setTab] = useState<"login" | "register">("login");
  const [loginState, login, loginPending] = useActionState(loginAction, initial);
  const [registerState, register, registerPending] = useActionState(registerAction, initial);

  return (
    <div className="w-full">
      <div className="mb-8 flex justify-center gap-8 border-b text-sm">
        <button
          type="button"
          onClick={() => setTab("login")}
          className={cn(
            "-mb-px border-b-2 px-1 pb-3 transition-colors",
            tab === "login" ? "border-foreground font-medium text-foreground" : "border-transparent text-muted-foreground hover:text-foreground",
          )}
        >
          تسجيل الدخول
        </button>
        <button
          type="button"
          onClick={() => setTab("register")}
          className={cn(
            "-mb-px border-b-2 px-1 pb-3 transition-colors",
            tab === "register" ? "border-foreground font-medium text-foreground" : "border-transparent text-muted-foreground hover:text-foreground",
          )}
        >
          حساب جديد
        </button>
      </div>

      {tab === "login" ? (
        <form action={login} className="space-y-5">
          <Field label="البريد الإلكتروني" htmlFor="login-email">
            <Input id="login-email" name="email" type="email" required autoComplete="email" placeholder="name@example.com" dir="ltr" />
          </Field>
          <Field label="كلمة المرور" htmlFor="login-password">
            <Input id="login-password" name="password" type="password" required autoComplete="current-password" />
          </Field>
          <Link href="/forgot-password" className="block text-start text-xs text-primary underline underline-offset-4">
            نسيت كلمة المرور؟
          </Link>
          {loginState.message ? (
            <p className="border-s-2 border-destructive bg-destructive/5 px-3 py-2 text-sm text-destructive">{loginState.message}</p>
          ) : null}
          <Button type="submit" className="w-full" disabled={loginPending}>
            {loginPending ? "جاري الدخول..." : "دخول"}
          </Button>

          <div className="flex items-center gap-3 py-1 text-xs text-muted-foreground">
            <span className="h-px flex-1 bg-border" />
            أو
            <span className="h-px flex-1 bg-border" />
          </div>
          <Button variant="outline" className="w-full" render={<a href="/api/auth/google" />}>
            المتابعة بـ Google
          </Button>
        </form>
      ) : (
        <form action={register} className="space-y-5">
          <Field label="الاسم" htmlFor="register-name">
            <Input id="register-name" name="name" required autoComplete="name" />
          </Field>
          <Field label="البريد الإلكتروني" htmlFor="register-email">
            <Input id="register-email" name="email" type="email" required autoComplete="email" placeholder="name@example.com" dir="ltr" />
          </Field>
          <PhoneField id="register-phone" label="رقم الجوال (اختياري)" required={false} />
          <Field label="كلمة المرور" htmlFor="register-password" hint="6 أحرف على الأقل">
            <Input id="register-password" name="password" type="password" required autoComplete="new-password" />
          </Field>

          <div className="space-y-4 border-t pt-5">
            <p className="text-sm font-medium">
              حساب منشأة للجملة <span className="font-normal text-muted-foreground">(اختياري)</span>
            </p>
            <div className="grid gap-4 sm:grid-cols-2">
              <Field label="اسم المنشأة" htmlFor="register-company">
                <Input id="register-company" name="companyName" placeholder="مدرسة، فندق، شركة..." />
              </Field>
              <Field label="نوع المنشأة" htmlFor="register-company-type">
                <select id="register-company-type" name="companyType" className={selectClass}>
                  <option value="">اختر</option>
                  {PLACE_TYPES.filter((type) => type !== "home").map((type) => (
                    <option key={type} value={type}>{PLACE_LABELS[type]}</option>
                  ))}
                </select>
              </Field>
            </div>
            <Field label="الرقم الضريبي" htmlFor="register-tax" hint="15 رقماً — يظهر في الفاتورة">
              <Input id="register-tax" name="taxNumber" inputMode="numeric" />
            </Field>
          </div>

          {registerState.message ? (
            <p className="border-s-2 border-destructive bg-destructive/5 px-3 py-2 text-sm text-destructive">{registerState.message}</p>
          ) : null}
          <Button type="submit" className="w-full" disabled={registerPending}>
            {registerPending ? "جاري التسجيل..." : "إنشاء الحساب"}
          </Button>
        </form>
      )}
    </div>
  );
}
