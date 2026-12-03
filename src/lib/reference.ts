// Extracts a human-readable reference number. Shared by orders, quotes and renewals.
export function reference(prefix: string) {
  const now = new Date();
  const day = `${now.getFullYear()}${String(now.getMonth() + 1).padStart(2, "0")}${String(now.getDate()).padStart(2, "0")}`;
  const random = Math.random().toString(36).slice(2, 7).toUpperCase();
  return `${prefix}-${day}-${random}`;
}
