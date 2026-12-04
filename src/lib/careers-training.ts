// Shared option lists for the Careers and Training modules.

export const JOB_EMPLOYMENT_TYPES = ["full_time", "part_time", "remote", "contract"] as const;
export type JobEmploymentType = (typeof JOB_EMPLOYMENT_TYPES)[number];

export const JOB_EMPLOYMENT_LABELS: Record<JobEmploymentType, string> = {
  full_time: "دوام كامل",
  part_time: "دوام جزئي",
  remote: "عن بُعد",
  contract: "عقد خدمات",
};

export const CAREER_STATUSES = ["new", "reviewing", "interview", "accepted", "rejected"] as const;
export type CareerStatus = (typeof CAREER_STATUSES)[number];

export const CAREER_STATUS_LABELS: Record<CareerStatus, string> = {
  new: "جديد",
  reviewing: "قيد المراجعة",
  interview: "مقابلة",
  accepted: "مقبول",
  rejected: "مرفوض",
};

export const TRAINING_MODES = ["onsite", "online", "hybrid"] as const;
export type TrainingMode = (typeof TRAINING_MODES)[number];

export const TRAINING_MODE_LABELS: Record<TrainingMode, string> = {
  onsite: "حضوري",
  online: "عبر الإنترنت",
  hybrid: "هجين",
};

export const TRAINING_CATEGORIES = [
  "technical",
  "safety",
  "management",
  "soft-skills",
  "general",
] as const;

export const TRAINING_CATEGORY_LABELS: Record<string, string> = {
  technical: "فني",
  safety: "السلامة والصحة المهنية",
  management: "إداري",
  "soft-skills": "مهارات شخصية",
  general: "عام",
};

export const TRAINING_STATUSES = ["new", "confirmed", "waiting", "cancelled", "completed"] as const;
export type TrainingStatus = (typeof TRAINING_STATUSES)[number];

export const TRAINING_STATUS_LABELS: Record<TrainingStatus, string> = {
  new: "جديد",
  confirmed: "مؤكد",
  waiting: "قائمة انتظار",
  cancelled: "ملغي",
  completed: "منتهي",
};
