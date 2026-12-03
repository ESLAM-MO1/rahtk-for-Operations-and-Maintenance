import { SprayCan, Wrench, Sparkles } from "lucide-react";
import type { LucideIcon } from "lucide-react";

export type ServiceContent = {
  slug: "cleaning" | "maintenance" | "deep-cleaning";
  title: string;
  tagline: string;
  intro: string;
  icon: LucideIcon;
  bullets: string[];
  sectors: string[];
};

export const servicePages: ServiceContent[] = [
  {
    slug: "cleaning",
    title: "عمال نظافة للمنشآت",
    tagline: "فريق مقيم أو زيارات مجدولة",
    intro:
      "نوفر عمالة نظافة مدرّبة للمدارس والشركات والمساجد والفنادق، بعقود شهرية أو سنوية، مع مشرف مسؤول ومتابعة يومية.",
    icon: SprayCan,
    bullets: [
      "عمالة نظامية مؤمّن عليها",
      "مشرف متابعة وخطة تنظيف مكتوبة",
      "مواد تنظيف من مصنعنا",
      "بديل فوري عند الغياب",
    ],
    sectors: ["مدارس", "شركات", "مساجد", "فنادق", "مستشفيات"],
  },
  {
    slug: "maintenance",
    title: "صيانة عامة",
    tagline: "سباكة وكهرباء وتكييف",
    intro:
      "فريق صيانة يغطي الأعطال اليومية والوقائية: سباكة، كهرباء، تكييف، وأعمال دهان بسيطة، بزيارات حسب العقد.",
    icon: Wrench,
    bullets: [
      "فنيون معتمدون",
      "استجابة خلال 24 ساعة",
      "قطع غيار أصلية",
      "تقرير لكل زيارة",
    ],
    sectors: ["مدارس", "مستشفيات", "فنادق", "شركات", "منازل"],
  },
  {
    slug: "deep-cleaning",
    title: "تنظيف عميق",
    tagline: "خزانات، سجاد، وواجهات",
    intro:
      "تنظيف وتعقيم شامل للخزانات والسجاد والكنب والواجهات الزجاجية، بمواد معتمدة وفريق متخصص.",
    icon: Sparkles,
    bullets: [
      "تعقيم خزانات مع شهادة",
      "غسيل سجاد وكنب بالبخار",
      "تنظيف واجهات زجاج وكلادينج",
      "تصوير قبل وبعد",
    ],
    sectors: ["مدارس", "مساجد", "فنادق", "شركات", "منازل"],
  },
];

export function findService(slug: string) {
  return servicePages.find((service) => service.slug === slug);
}
