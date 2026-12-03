"use client";

import { useActionState, useState } from "react";
import { Camera, CheckCircle2, LockKeyhole, Save } from "lucide-react";
import { Input } from "@/components/ui/input";
import { Field, selectClass } from "@/components/forms/field";
import { PhoneField } from "@/components/forms/phone-field";
import { Button } from "@/components/ui/button";
import { updateProfile, changePassword, type ProfileState } from "@/modules/account/actions";
import { COUNTRIES } from "@/components/forms/phone-field";
import { cn } from "@/lib/utils";

const initial: ProfileState = { ok: false };

export type ProfileData = {
  name: string;
  email: string;
  phone: string | null;
  avatarUrl: string | null;
};

function countryCodeFor(phone: string | null): string {
  if (!phone) return "+966";
  const digits = phone.replace(/\D/g, "");
  if (digits.startsWith("966")) return "+966";
  return COUNTRIES.find((c) => c.code === `+${digits.slice(0, c.code.replace("+", "").length)}`)?.code ?? "+966";
}

function localPart(phone: string | null): string {
  if (!phone) return "";
  const code = countryCodeFor(phone);
  const digits = phone.replace(/\D/g, "");
  const codeDigits = code.replace(/\D/g, "");
  return digits.startsWith(codeDigits) ? digits.slice(codeDigits.length) : digits;
}

export function ProfilePanel({ profile }: { profile: ProfileData }) {
  const [profileState, profileAction, profilePending] = useActionState(updateProfile, initial);
  const [passwordState, passwordAction, passwordPending] = useActionState(changePassword, initial);
  const [preview, setPreview] = useState<string>(profile.avatarUrl ?? "");
  const [tab, setTab] = useState<"details" | "security">("details");

  const initials = profile.name.trim().slice(0, 2);

  return (
    <div className="rounded-xl border border-border bg-card p-6 shadow-sm sm:p-8">
      <div className="mb-6 flex items-center gap-4 border-b border-border pb-6">
        <div className="relative">
          <div className="grid size-20 place-items-center overflow-hidden rounded-full border-2 border-primary/20 bg-gradient-to-br from-secondary to-accent text-xl font-bold text-primary">
            {preview ? (
              // eslint-disable-next-line @next/next/no-img-element
              <img src={preview} alt="صورة الملف الشخصي" className="size-full object-cover" />
            ) : (
              initials
            )}
          </div>
          <label className="absolute -bottom-1 -end-1 grid size-8 cursor-pointer place-items-center rounded-full border-2 border-card bg-primary text-primary-foreground shadow-sm">
            <Camera className="size-4" />
            <input
              type="file"
              accept="image/*"
              className="sr-only"
              onChange={(event) => {
                const file = event.target.files?.[0];
                if (!file) return;
                if (file.size > 1_500_000) return;
                const reader = new FileReader();
                reader.onload = () => {
                  const result = String(reader.result ?? "");
                  setPreview(result);
                  const hidden = document.getElementById("avatarUrl") as HTMLInputElement | null;
                  if (hidden) hidden.value = result;
                };
                reader.readAsDataURL(file);
              }}
            />
          </label>
        </div>
        <div className="min-w-0">
          <h2 className="text-lg font-bold">{profile.name}</h2>
          <p className="truncate text-sm text-muted-foreground" dir="ltr">{profile.email}</p>
        </div>
      </div>

      <div className="mb-6 flex gap-6 border-b text-sm">
        <button
          type="button"
          onClick={() => setTab("details")}
          className={cn("-mb-px border-b-2 px-1 pb-3", tab === "details" ? "border-primary font-bold text-primary" : "border-transparent text-muted-foreground")}
        >
          البيانات الشخصية
        </button>
        <button
          type="button"
          onClick={() => setTab("security")}
          className={cn("-mb-px border-b-2 px-1 pb-3", tab === "security" ? "border-primary font-bold text-primary" : "border-transparent text-muted-foreground")}
        >
          الأمان وكلمة المرور
        </button>
      </div>

      {tab === "details" ? (
        <form action={profileAction} className="space-y-5">
          <input id="avatarUrl" type="hidden" name="avatarUrl" defaultValue={profile.avatarUrl ?? ""} />
          <div className="grid gap-5 sm:grid-cols-2">
            <Field label="الاسم" htmlFor="profile-name">
              <Input id="profile-name" name="name" required defaultValue={profile.name} />
            </Field>
            <Field label="البريد الإلكتروني" htmlFor="profile-email">
              <Input id="profile-email" name="email" type="email" required defaultValue={profile.email} dir="ltr" />
            </Field>
          </div>
          <PhoneField
            id="profile-phone"
            label="رقم الجوال (اختياري)"
            required={false}
            defaultCode={countryCodeFor(profile.phone)}
            defaultValue={localPart(profile.phone)}
          />
          {profileState.message ? (
            <p className={cn(
              "border-s-2 px-3 py-2 text-sm",
              profileState.ok ? "border-primary bg-primary/5 text-primary" : "border-destructive bg-destructive/5 text-destructive",
            )}>
              {profileState.ok && <CheckCircle2 className="me-1 inline size-4" />}
              {profileState.message}
            </p>
          ) : null}
          <Button type="submit" disabled={profilePending}>
            <Save className="size-4" />
            {profilePending ? "جاري الحفظ..." : "حفظ التغييرات"}
          </Button>
        </form>
      ) : (
        <form action={passwordAction} className="max-w-md space-y-5">
          <Field label="كلمة المرور الحالية" htmlFor="current-password">
            <Input id="current-password" name="current" type="password" required autoComplete="current-password" />
          </Field>
          <Field label="كلمة المرور الجديدة" htmlFor="next-password" hint="6 أحرف على الأقل">
            <Input id="next-password" name="next" type="password" required autoComplete="new-password" />
          </Field>
          {passwordState.message ? (
            <p className={cn(
              "border-s-2 px-3 py-2 text-sm",
              passwordState.ok ? "border-primary bg-primary/5 text-primary" : "border-destructive bg-destructive/5 text-destructive",
            )}>
              {passwordState.ok && <CheckCircle2 className="me-1 inline size-4" />}
              {passwordState.message}
            </p>
          ) : null}
          <Button type="submit" disabled={passwordPending}>
            <LockKeyhole className="size-4" />
            {passwordPending ? "جاري التحديث..." : "تغيير كلمة المرور"}
          </Button>
        </form>
      )}
    </div>
  );
}
