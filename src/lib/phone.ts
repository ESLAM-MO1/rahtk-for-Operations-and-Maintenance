// Normalizes an international phone number from a country code + local number.
// Keeps legacy Saudi numbers stored as "05xxxxxxxx" working unchanged.
export function normalizePhone(rawCode: FormDataEntryValue | null, rawLocal: FormDataEntryValue | null): string {
  const local = String(rawLocal ?? "").replace(/[^\d]/g, "");
  const code = String(rawCode ?? "").trim();

  if (!local) return "";

  // Legacy: no code supplied (e.g. old seeded account 0500000000).
  if (!code) return local;

  const digits = code.replace(/\D/g, "");

  // Saudi numbers are stored locally as 05xxxxxxxx across the DB and seed.
  // Keep that canonical form so login matches existing accounts.
  if (digits === "966") {
    if (local.startsWith("0")) return local; // 05xxxxxxxx
    if (local.startsWith("966")) return `0${local.slice(3)}`; // 9665xxxxxxxx pasted
    return `05${local}`; // 5xxxxxxxx typed without the leading zero
  }

  // Other countries: store as +code + local digits.
  return `+${digits}${local.startsWith("0") ? local.slice(1) : local}`;
}

// Accepts Saudi local format (05xxxxxxxx) or international (+code + digits).
export const phonePattern = /^(?:05\d{8}|\+\d{7,15})$/;
