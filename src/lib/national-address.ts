import { z } from "zod";

/**
 * Saudi National Address (العنوان الوطني) — the single shape used everywhere
 * in the project. Any address form / record must use exactly these 7 fields.
 */
export const NATIONAL_ADDRESS_FIELDS = [
  { key: "city", label: "المدينة", placeholder: "الرياض", required: true, hint: "" },
  { key: "district", label: "الحي", placeholder: "حي الملقا", required: true, hint: "" },
  { key: "street", label: "الشارع", placeholder: "شارع العروبة", required: true, hint: "" },
  { key: "buildingNumber", label: "رقم المبنى", placeholder: "1234", required: true, hint: "" },
  { key: "postalCode", label: "الرمز البريدي", placeholder: "12345", required: true, hint: "5 أرقام" },
  { key: "additionalNumber", label: "الرقم الإضافي", placeholder: "5678", required: false, hint: "اختياري" },
  { key: "shortAddress", label: "العنوان الوطني المختصر", placeholder: "RRYA2929", required: true, hint: "مثال: RRYA2929" },
] as const;

export type NationalAddressKey = (typeof NATIONAL_ADDRESS_FIELDS)[number]["key"];

export type NationalAddress = {
  city: string;
  district: string;
  street: string;
  buildingNumber: string;
  postalCode: string;
  additionalNumber: string;
  shortAddress: string;
};

/** Zod schema — spread into any action's object schema. */
export const nationalAddressSchema = z.object({
  city: z.string().trim().min(2, "اكتب المدينة"),
  district: z.string().trim().min(2, "اكتب الحي"),
  street: z.string().trim().min(2, "اكتب الشارع"),
  buildingNumber: z.string().trim().min(1, "اكتب رقم المبنى"),
  postalCode: z.string().trim().regex(/^\d{5}$/, "الرمز البريدي 5 أرقام"),
  additionalNumber: z.string().trim().optional().or(z.literal("")),
  shortAddress: z.string().trim().min(4, "اكتب العنوان الوطني المختصر"),
});

/** Optional variant for records where address is not mandatory (e.g. Quote). */
export const optionalNationalAddressSchema = z.object({
  city: z.string().trim().optional().or(z.literal("")),
  district: z.string().trim().optional().or(z.literal("")),
  street: z.string().trim().optional().or(z.literal("")),
  buildingNumber: z.string().trim().optional().or(z.literal("")),
  postalCode: z.string().trim().optional().or(z.literal("")),
  additionalNumber: z.string().trim().optional().or(z.literal("")),
  shortAddress: z.string().trim().optional().or(z.literal("")),
});

/** Read the 7 fields from FormData. `prefix` lets a form carry two addresses. */
export function readNationalAddress(formData: FormData, prefix = ""): NationalAddress {
  const get = (key: NationalAddressKey) => String(formData.get(`${prefix}${key}`) ?? "").trim();
  return {
    city: get("city"),
    district: get("district"),
    street: get("street"),
    buildingNumber: get("buildingNumber"),
    postalCode: get("postalCode"),
    additionalNumber: get("additionalNumber"),
    shortAddress: get("shortAddress"),
  };
}

/** Human-readable one-liner for admin panels / emails. */
export function formatNationalAddress(a: Partial<NationalAddress> | null | undefined): string {
  if (!a) return "—";
  const parts = [
    a.city && `المدينة: ${a.city}`,
    a.district && `الحي: ${a.district}`,
    a.street && `الشارع: ${a.street}`,
    a.buildingNumber && `رقم المبنى: ${a.buildingNumber}`,
    a.postalCode && `الرمز البريدي: ${a.postalCode}`,
    a.additionalNumber && `الرقم الإضافي: ${a.additionalNumber}`,
    a.shortAddress && `المختصر: ${a.shortAddress}`,
  ].filter(Boolean);
  return parts.length ? parts.join(" · ") : "—";
}

/** Legacy snapshots only stored {city, district, street, details}. Normalize them. */
export function normalizeAddressSnapshot(value: unknown): Partial<NationalAddress> & Record<string, unknown> {
  if (!value || typeof value !== "object") return {};
  const raw = value as Record<string, unknown>;
  const str = (key: string) => (typeof raw[key] === "string" ? String(raw[key]) : "");
  return {
    ...raw,
    city: str("city"),
    district: str("district"),
    street: str("street"),
    buildingNumber: str("buildingNumber"),
    postalCode: str("postalCode"),
    additionalNumber: str("additionalNumber"),
    shortAddress: str("shortAddress"),
  };
}
