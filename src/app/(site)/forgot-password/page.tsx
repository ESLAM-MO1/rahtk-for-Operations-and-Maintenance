import type { Metadata } from "next";
import { ForgotPasswordForm } from "@/components/auth/forgot-password-form";

export const metadata: Metadata = { title: "استعادة كلمة المرور" };

export default function ForgotPasswordPage() {
  return (
    <main className="mx-auto flex min-h-[65vh] max-w-md items-center px-4 py-16">
      <div className="w-full rounded-2xl border border-border bg-card p-8 shadow-sm">
        <h1 className="text-2xl font-bold">نسيت كلمة المرور؟</h1>
        <p className="mt-2 mb-8 text-sm leading-7 text-muted-foreground">
          أدخل بريدك الإلكتروني وسنرسل لك رابطاً آمناً لإعادة تعيين كلمة المرور.
        </p>
        <ForgotPasswordForm />
      </div>
    </main>
  );
}
