// Shared label maps + option lists. Every admin-facing status is Arabic.

export const ENTITY_TYPES = [
  "individual",
  "company",
  "school",
  "hospital",
  "bank",
  "government",
  "other",
] as const;
export type EntityType = (typeof ENTITY_TYPES)[number];

export const ENTITY_LABELS: Record<EntityType, string> = {
  individual: "أفراد",
  company: "منشآت",
  school: "مدارس",
  hospital: "مستشفيات",
  bank: "بنوك",
  government: "جهات حكومية",
  other: "أخرى",
};

// Sub-options shown when "جهات حكومية" is selected.
export const GOVERNMENT_ENTITIES = [
  "مركز شرطة",
  "مركز مرور",
  "مركز جوازات",
  "ديوان المحاسبة",
  "مجلس أمانة",
  "إمارة",
  "بلدية",
  "جهة تعليمية",
  "جهة صحية",
  "وزارة",
  "هيئة حكومية",
  "أخرى",
] as const;

export const GOVERNMENT_ENTITY_PLACEHOLDER = "اكتب مسمى الجهة (مثال: مركز شرطة الملز)";

// ── Quote / request statuses ────────────────────────────────────────────────
export const QUOTE_STATUSES = ["requested", "quoted", "won", "lost"] as const;
export type QuoteStatus = (typeof QUOTE_STATUSES)[number];

export const QUOTE_STATUS_LABELS: Record<QuoteStatus, string> = {
  requested: "تم الاستلام",
  quoted: "تم إرسال العرض",
  won: "تم القبول",
  lost: "مرفوض / لم يتم",
};

export const SERVICE_STATUSES = ["new", "contacted", "scheduled", "done", "cancelled"] as const;
export type ServiceStatus = (typeof SERVICE_STATUSES)[number];

export const SERVICE_STATUS_LABELS: Record<ServiceStatus, string> = {
  new: "جديد",
  contacted: "تم التواصل",
  scheduled: "مجدول",
  done: "منجز",
  cancelled: "ملغي",
};

export const LEAD_STATUSES = ["new", "read", "replied", "closed"] as const;
export type LeadStatus = (typeof LEAD_STATUSES)[number];

export const LEAD_STATUS_LABELS: Record<LeadStatus, string> = {
  new: "جديدة",
  read: "مقروءة",
  replied: "تم الرد",
  closed: "مغلقة",
};

export const ORDER_STATUSES = ["pending", "confirmed", "shipped", "delivered", "cancelled"] as const;
export type OrderStatus = (typeof ORDER_STATUSES)[number];

export const ORDER_STATUS_LABELS: Record<OrderStatus, string> = {
  pending: "بانتظار التأكيد",
  confirmed: "مؤكد",
  shipped: "قيد التوصيل",
  delivered: "تم التوصيل",
  cancelled: "ملغي",
};

export const REVIEW_STATUSES = ["pending", "approved", "rejected"] as const;
export const REVIEW_STATUS_LABELS: Record<string, string> = {
  pending: "بانتظار المراجعة",
  approved: "معتمد",
  rejected: "مرفوض",
};

export const COMPANY_STATUSES = ["pending", "approved", "rejected"] as const;
export const COMPANY_STATUS_LABELS: Record<string, string> = {
  pending: "بانتظار الاعتماد",
  approved: "معتمد",
  rejected: "مرفوض",
};

export const SUBSCRIPTION_STATUSES = ["active", "paused", "cancelled"] as const;
export const SUBSCRIPTION_STATUS_LABELS: Record<string, string> = {
  active: "نشط",
  paused: "موقوف",
  cancelled: "ملغي",
};

export const BOOKING_STATUSES = ["scheduled", "completed", "cancelled"] as const;
export const BOOKING_STATUS_LABELS: Record<string, string> = {
  scheduled: "مجدول",
  completed: "منجز",
  cancelled: "ملغي",
};

// ── Contracts ───────────────────────────────────────────────────────────────
export const CONTRACT_STATUSES = ["draft", "sent", "agreed", "declined", "expired"] as const;
export type ContractStatus = (typeof CONTRACT_STATUSES)[number];

export const CONTRACT_STATUS_LABELS: Record<ContractStatus, string> = {
  draft: "مسودة",
  sent: "أُرسل للعميل",
  agreed: "موقّع من العميل",
  declined: "مرفوض",
  expired: "منتهي",
};

export const CONTRACT_DURATIONS = [
  { value: "12m", label: "12 شهر" },
  { value: "6m", label: "6 أشهر" },
  { value: "visit", label: "زيارة واحدة" },
  { value: "supply", label: "توريد لمرة واحدة" },
  { value: "clean", label: "تنظيف لمرة واحدة" },
] as const;

export const CONTRACT_SERVICE_TYPES = [
  { value: "maintenance", label: "تشغيل وصيانة" },
  { value: "supply", label: "توريد منتجات نظافة" },
  { value: "general", label: "تنظيف عام" },
  { value: "special", label: "تنظيف خاص" },
  { value: "both", label: "تنظيف عام + خاص" },
  { value: "all", label: "الكل" },
  { value: "other", label: "أخرى" },
] as const;

export const CONTRACT_SERVICE_LABELS: Record<string, string> = {
  maintenance: "تشغيل وصيانة",
  supply: "توريد منتجات نظافة",
  general: "تنظيف عام",
  special: "تنظيف خاص",
  both: "تنظيف عام + خاص",
  all: "الكل",
  other: "أخرى",
};

export const CONTRACT_PAYMENT_METHODS = [
  { value: "single", label: "دفعة واحدة" },
  { value: "monthly", label: "شهري" },
  { value: "quarterly", label: "ربع سنوي" },
  { value: "per-visit", label: "حسب كل زيارة" },
  { value: "per-supply", label: "حسب كل توريد" },
  { value: "per-clean", label: "حسب كل تنظيف" },
] as const;

export const CONTRACT_PAYMENT_LABELS: Record<string, string> = {
  single: "دفعة واحدة",
  monthly: "شهري",
  quarterly: "ربع سنوي",
  "per-visit": "حسب كل زيارة",
  "per-supply": "حسب كل توريد",
  "per-clean": "حسب كل تنظيف",
};

export const CONTRACT_SETTLEMENT_METHODS = [
  { value: "transfer", label: "تحويل بنكي لحساب الشركة" },
  { value: "mada", label: "مدى" },
  { value: "applepay", label: "Apple Pay" },
] as const;

export const CONTRACT_SETTLEMENT_LABELS: Record<string, string> = {
  transfer: "تحويل بنكي لحساب الشركة",
  mada: "مدى",
  applepay: "Apple Pay",
};

export const CONTRACT_WARRANTY_OPTIONS = [
  { value: "30", label: "30 يوم" },
  { value: "90", label: "90 يوم" },
] as const;

export const CONTRACT_RESPONSE_OPTIONS = [
  { value: "2", label: "2 - 4 ساعات" },
] as const;

// ── Referrals ───────────────────────────────────────────────────────────────
export const REFERRAL_AREAS = ["الرياض", "جدة", "مكة", "المدينة", "الدمام", "أخرى"] as const;

export const REFERRAL_HOUSING_TYPES = [
  "عمارة",
  "فيلا",
  "شقة",
  "قصر",
  "استراحة",
  "مزرعة",
  "محل تجاري",
  "مكتب",
  "مدرسة",
  "مستشفى",
  "بنك",
  "جهة حكومية",
  "أخرى",
] as const;

export const REFERRAL_SERVICES = [
  "تشغيل وصيانة",
  "توريد منتجات نظافة",
  "تنظيف عام",
  "تنظيف خاص",
  "لا أعرف",
] as const;

export const REFERRAL_STATUSES = ["new", "contacted", "interested", "contracted", "not_interested"] as const;
export type ReferralStatus = (typeof REFERRAL_STATUSES)[number];

export const REFERRAL_STATUS_LABELS: Record<ReferralStatus, string> = {
  new: "جديد",
  contacted: "تم التواصل",
  interested: "مهتم",
  contracted: "تم التعاقد",
  not_interested: "غير مهتم",
};

/** Generic lookup that always returns a readable Arabic label. */
export function labelFor<T extends string>(
  labels: Record<string, string>,
  value: string | null | undefined,
  fallback = "",
): string {
  if (!value) return fallback;
  return labels[value] ?? value;
}
