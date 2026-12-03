import type { Metadata } from "next";
import { ResetPasswordForm } from "@/components/auth/reset-password-form";

export const metadata: Metadata = { title: "كلمة مرور جديدة" };
export const dynamic = "force-dynamic";

export default async function ResetPasswordPage({
  searchParams,
}: {
  searchParams: Promise<{ token?: string }>;
}) {
  const params = await searchParams;

  return (
    <main className="mx-auto flex min-h-[65vh] max-w-md items-center px-4 py-16">
      <div className="w-full rounded-2xl border border-border bg-card p-8 shadow-sm">
        <h1 className="text-2xl font-bold">كلمة مرور جديدة</h1>
        <p className="mt-2 mb-8 text-sm leading-7 text-muted-foreground">اختر كلمة مرور جديدة لحسابك في راحتك.</p>
        <ResetPasswordForm token={params.token ?? ""} />
      </div>
    </main>
  );
}
