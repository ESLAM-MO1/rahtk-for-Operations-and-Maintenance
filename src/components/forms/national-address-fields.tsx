import type { ChangeEvent } from "react";
import { Field } from "@/components/forms/field";
import { Input } from "@/components/ui/input";
import {
  NATIONAL_ADDRESS_FIELDS,
  type NationalAddress,
  type NationalAddressKey,
} from "@/lib/national-address";

/**
 * The one and only address UI. Renders the 7 Saudi National Address fields
 * in the exact order required by the business:
 * المدينة / الحي / الشارع / رقم المبنى / الرمز البريدي / الرقم الإضافي / العنوان الوطني المختصر
 *
 * Uncontrolled by default (plain FormData). Pass `values` + `onChange` for
 * React-controlled forms that ship their payload through a hidden field.
 */
export function NationalAddressFields({
  prefix = "",
  defaults,
  title = "العنوان الوطني",
  description = "المدينة، الحي، الشارع، رقم المبنى، الرمز البريدي، الرقم الإضافي، العنوان الوطني المختصر",
  optional = false,
  values,
  onChange,
}: {
  prefix?: string;
  defaults?: Partial<NationalAddress>;
  title?: string;
  description?: string;
  optional?: boolean;
  values?: Partial<NationalAddress>;
  onChange?: (key: NationalAddressKey, value: string) => void;
}) {
  const controlled = values !== undefined;

  return (
    <fieldset className="rounded-xl border border-border bg-secondary/20 p-4 sm:p-5">
      <legend className="px-2 text-sm font-semibold">{title}</legend>
      {description ? <p className="mb-4 text-xs leading-5 text-muted-foreground">{description}</p> : null}
      <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
        {NATIONAL_ADDRESS_FIELDS.map((field) => {
          const id = `${prefix}${field.key}`;
          const required = !optional && field.required;
          const ltr =
            field.key === "shortAddress" ||
            field.key === "postalCode" ||
            field.key === "additionalNumber" ||
            field.key === "buildingNumber";

          return (
            <Field key={field.key} label={field.label} htmlFor={id} hint={field.hint || undefined} required={required}>
              <Input
                id={id}
                name={id}
                required={required}
                placeholder={field.placeholder}
                dir={ltr ? "ltr" : undefined}
                inputMode={
                  field.key === "postalCode" || field.key === "additionalNumber" || field.key === "buildingNumber"
                    ? "numeric"
                    : undefined
                }
                maxLength={field.key === "postalCode" ? 5 : undefined}
                {...(controlled
                  ? {
                      value: values[field.key] ?? "",
                      onChange: (event: ChangeEvent<HTMLInputElement>) =>
                        onChange?.(field.key, event.target.value),
                    }
                  : {
                      defaultValue:
                        (defaults?.[field.key] as string | undefined) ?? (field.key === "city" ? "الرياض" : ""),
                    })}
              />
            </Field>
          );
        })}
      </div>
    </fieldset>
  );
}
