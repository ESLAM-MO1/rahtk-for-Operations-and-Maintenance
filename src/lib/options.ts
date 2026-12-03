export const SIZES = ["small", "medium", "large", "carton"] as const;
export type Size = (typeof SIZES)[number];

export const SIZE_LABELS: Record<Size, string> = {
  small: "صغير",
  medium: "وسط",
  large: "كبير",
  carton: "كرتون",
};

export const SCENTS = ["oud", "lavender", "lemon", "unscented"] as const;
export type Scent = (typeof SCENTS)[number];

export const SCENT_LABELS: Record<Scent, string> = {
  oud: "عود",
  lavender: "لافندر",
  lemon: "ليمون",
  unscented: "بدون رائحة",
};

export const PLACE_TYPES = ["school", "hospital", "mosque", "hotel", "restaurant", "office", "home", "car"] as const;
export type PlaceType = (typeof PLACE_TYPES)[number];

export const PLACE_LABELS: Record<(typeof PLACE_TYPES)[number], string> = {
  school: "مدرسة",
  hospital: "مستشفى",
  mosque: "مسجد",
  hotel: "فندق",
  restaurant: "مطعم",
  office: "شركة",
  home: "منزل",
  car: "سيارة",
};

export const SERVICE_KINDS = ["cleaning", "maintenance", "deep-cleaning"] as const;
export type ServiceKind = (typeof SERVICE_KINDS)[number];

export const SERVICE_LABELS: Record<(typeof SERVICE_KINDS)[number], string> = {
  cleaning: "عمال نظافة",
  maintenance: "صيانة عامة",
  "deep-cleaning": "تنظيف عميق",
};

export const ORDER_STATUS = ["pending", "confirmed", "shipped", "delivered", "cancelled"] as const;
export const PAYMENT_METHODS = ["cod", "transfer", "card"] as const;
