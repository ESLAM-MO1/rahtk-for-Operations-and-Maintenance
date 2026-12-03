"use client";

import { useState } from "react";
import { Field, selectClass } from "@/components/forms/field";
import { cn } from "@/lib/utils";

// Country dial codes — Saudi Arabia is the default.
export const COUNTRIES = [
  { code: "+966", name: "السعودية", flag: "🇸🇦", placeholder: "05xxxxxxxx" },
  { code: "+971", name: "الإمارات", flag: "🇦🇪", placeholder: "05xxxxxxxx" },
  { code: "+965", name: "الكويت", flag: "🇰🇼", placeholder: "9xxxxxxxx" },
  { code: "+974", name: "قطر", flag: "🇶🇦", placeholder: "3xxxxxxxx" },
  { code: "+973", name: "البحرين", flag: "🇧🇭", placeholder: "3xxxxxxxx" },
  { code: "+968", name: "عُمان", flag: "🇴🇲", placeholder: "9xxxxxxxx" },
  { code: "+962", name: "الأردن", flag: "🇯🇴", placeholder: "7xxxxxxxx" },
  { code: "+961", name: "لبنان", flag: "🇱🇧", placeholder: "3xxxxxxxx" },
  { code: "+20", name: "مصر", flag: "🇪🇬", placeholder: "1xxxxxxxxxx" },
  { code: "+212", name: "المغرب", flag: "🇲🇦", placeholder: "6xxxxxxxxx" },
  { code: "+213", name: "الجزائر", flag: "🇩🇿", placeholder: "5xxxxxxxxx" },
  { code: "+216", name: "تونس", flag: "🇹🇳", placeholder: "2xxxxxxxxx" },
  { code: "+218", name: "ليبيا", flag: "🇱🇾", placeholder: "9xxxxxxxxx" },
  { code: "+964", name: "العراق", flag: "🇮🇶", placeholder: "7xxxxxxxxx" },
  { code: "+963", name: "سوريا", flag: "🇸🇾", placeholder: "9xxxxxxxxx" },
  { code: "+967", name: "اليمن", flag: "🇾🇪", placeholder: "7xxxxxxxxx" },
  { code: "+970", name: "فلسطين", flag: "🇵🇸", placeholder: "5xxxxxxxxx" },
  { code: "+44", name: "المملكة المتحدة", flag: "🇬🇧", placeholder: "7xxxxxxxxxx" },
  { code: "+1", name: "الولايات المتحدة", flag: "🇺🇸", placeholder: "202xxxxxxxx" },
  { code: "+49", name: "ألمانيا", flag: "🇩🇪", placeholder: "1xxxxxxxxxx" },
  { code: "+33", name: "فرنسا", flag: "🇫🇷", placeholder: "6xxxxxxxxxx" },
  { code: "+90", name: "تركيا", flag: "🇹🇷", placeholder: "5xxxxxxxxxx" },
  { code: "+91", name: "الهند", flag: "🇮🇳", placeholder: "9xxxxxxxxx" },
  { code: "+86", name: "الصين", flag: "🇨🇳", placeholder: "13xxxxxxxxx" },
  { code: "+27", name: "جنوب أفريقيا", flag: "🇿🇦", placeholder: "8xxxxxxxxx" },
] as const;

type PhoneFieldProps = {
  label?: string;
  id: string;
  name?: string;
  required?: boolean;
  hint?: string;
  defaultCode?: string;
  defaultValue?: string;
};

export function PhoneField({
  label = "رقم الجوال",
  id,
  name = "phone",
  required = true,
  hint,
  defaultCode = "+966",
  defaultValue = "",
}: PhoneFieldProps) {
  const [code, setCode] = useState<string>(defaultCode);
  const current = COUNTRIES.find((c) => c.code === code) ?? COUNTRIES[0];

  return (
    <Field label={label} htmlFor={id} hint={hint}>
      <div className="flex gap-2" dir="ltr">
        <select
          aria-label="كود البلاد"
          className={cn(selectClass, "w-[104px] shrink-0 px-2 text-center")}
          value={code}
          onChange={(e) => setCode(e.target.value)}
        >
          {COUNTRIES.map((c) => (
            <option key={c.code} value={c.code}>
              {c.flag} {c.code}
            </option>
          ))}
        </select>
        {/* Hidden canonical value sent to the server as +9665xxxxxxxx */}
        <input type="hidden" name={name} value={code} />
        <input
          id={id}
          name={`${name}-local`}
          defaultValue={defaultValue}
          type="tel"
          required={required}
          inputMode="tel"
          placeholder={current.placeholder}
          className="h-10 w-full rounded-md border border-input bg-background px-3 text-sm outline-none placeholder:text-muted-foreground focus-visible:ring-2 focus-visible:ring-ring/40"
        />
      </div>
    </Field>
  );
}
