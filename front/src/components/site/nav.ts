export const mainNav = [
  { label: "الرئيسية", href: "/" },
  { label: "من نحن", href: "/about" },
  { label: "المتجر", href: "/shop", external: true },
  { label: "الباقات", href: "/packages" },
  { label: "التشغيل والصيانة", href: "/services" },
  { label: "عرض سعر", href: "/quote" },
  { label: "رشّح عميلاً", href: "/referral" },
  { label: "الوظائف", href: "/careers" },
  { label: "التدريب", href: "/training" },
  { label: "تواصل معنا", href: "/contact" },
] as const;

export const storeCategories = [
  { label: "العناية الشخصية", href: "/shop/personal-care" },
  { label: "المطهرات والمعقمات", href: "/shop/disinfectants" },
  { label: "غسيل الملابس", href: "/shop/laundry" },
  { label: "نظافة المنزل", href: "/shop/home-cleaning" },
  { label: "قاتل الحشرات", href: "/shop/insect-control" },
  { label: "النظافة المؤسسية", href: "/shop/institutional" },
  { label: "العناية بالسيارات", href: "/shop/car-care" },
  { label: "الصناعي والثقيل", href: "/shop/industrial" },
] as const;
