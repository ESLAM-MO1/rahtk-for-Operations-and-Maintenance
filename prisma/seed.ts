import { PrismaClient } from "@prisma/client";
import bcrypt from "bcryptjs";

const db = new PrismaClient();

type Sub = { slug: string; nameAr: string; basePrice: number };
type Cat = { slug: string; nameAr: string; nameEn: string; tagline: string; icon: string; subs: Sub[] };

const categories: Cat[] = [
  {
    slug: "personal-care",
    nameAr: "العناية الشخصية",
    nameEn: "Personal Care",
    tagline: "صابون وشامبو ومعقمات للاستخدام اليومي",
    icon: "sparkles",
    subs: [
      { slug: "liquid-soap", nameAr: "صابون سائل", basePrice: 1200 },
      { slug: "bar-soap", nameAr: "صابون صلب", basePrice: 800 },
      { slug: "body-powder", nameAr: "بودرة جسم", basePrice: 1000 },
      { slug: "shampoo", nameAr: "شامبو وبلسم", basePrice: 1500 },
      { slug: "sanitizers", nameAr: "معقمات شخصية", basePrice: 900 },
    ],
  },
  {
    slug: "disinfectants",
    nameAr: "المطهرات والمعقمات",
    nameEn: "Disinfectants",
    tagline: "تعقيم معتمد للأسطح والأرضيات والهواء",
    icon: "shield-check",
    subs: [
      { slug: "surface", nameAr: "مطهرات أسطح", basePrice: 1100 },
      { slug: "floor", nameAr: "معقمات أرضيات", basePrice: 1400 },
      { slug: "air", nameAr: "معقمات هواء", basePrice: 1200 },
      { slug: "medical", nameAr: "مطهرات طبية", basePrice: 1600 },
    ],
  },
  {
    slug: "laundry",
    nameAr: "غسيل الملابس",
    nameEn: "Laundry",
    tagline: "غسيل ومنعم ومزيلات بقع بروائح ثابتة",
    icon: "washing-machine",
    subs: [
      { slug: "detergent", nameAr: "صابون غسيل", basePrice: 1300 },
      { slug: "softener", nameAr: "منعمات", basePrice: 1100 },
      { slug: "stain-remover", nameAr: "مزيلات بقع", basePrice: 1000 },
      { slug: "freshener", nameAr: "معطر ملابس", basePrice: 900 },
    ],
  },
  {
    slug: "home-cleaning",
    nameAr: "نظافة المنزل",
    nameEn: "Home Cleaning",
    tagline: "منظفات كل ركن في البيت",
    icon: "house",
    subs: [
      { slug: "dishes", nameAr: "منظف أطباق", basePrice: 1000 },
      { slug: "glass", nameAr: "منظف زجاج", basePrice: 900 },
      { slug: "bathroom", nameAr: "منظف حمامات", basePrice: 1100 },
      { slug: "kitchen", nameAr: "منظف مطابخ", basePrice: 1200 },
      { slug: "floors", nameAr: "منظف أرضيات", basePrice: 1300 },
    ],
  },
  {
    slug: "insect-control",
    nameAr: "قاتل الحشرات",
    nameEn: "Insect Control",
    tagline: "حلول آمنة وفعالة للحشرات الزاحفة والطائرة",
    icon: "bug",
    subs: [
      { slug: "crawling", nameAr: "قاتل حشرات زاحفة", basePrice: 1200 },
      { slug: "flying", nameAr: "قاتل حشرات طائرة", basePrice: 1100 },
      { slug: "repellent", nameAr: "طارد حشرات", basePrice: 1000 },
    ],
  },
  {
    slug: "institutional",
    nameAr: "النظافة المؤسسية",
    nameEn: "Institutional",
    tagline: "أسعار جملة بالكرتون للمدارس والمستشفيات والفنادق",
    icon: "building-2",
    subs: [
      { slug: "schools", nameAr: "للمدارس", basePrice: 18000 },
      { slug: "hospitals", nameAr: "للمستشفيات", basePrice: 20000 },
      { slug: "hotels", nameAr: "للفنادق والمطاعم", basePrice: 19000 },
      { slug: "mosques", nameAr: "للمساجد والمكاتب", basePrice: 15000 },
    ],
  },
  {
    slug: "car-care",
    nameAr: "العناية بالسيارات",
    nameEn: "Car Care",
    tagline: "شامبو وملمع ومنظف داخلية",
    icon: "car",
    subs: [
      { slug: "shampoo", nameAr: "شامبو سيارات", basePrice: 1300 },
      { slug: "tire-shine", nameAr: "ملمع كفرات", basePrice: 1100 },
      { slug: "interior", nameAr: "منظف داخلية", basePrice: 1000 },
      { slug: "freshener", nameAr: "معطر سيارة", basePrice: 800 },
    ],
  },
  {
    slug: "industrial",
    nameAr: "الصناعي والثقيل",
    nameEn: "Industrial",
    tagline: "منظفات مصانع ومزيلات شحوم للاستخدام الشاق",
    icon: "factory",
    subs: [
      { slug: "factory", nameAr: "منظف مصانع", basePrice: 2200 },
      { slug: "degreaser", nameAr: "مزيل شحوم صناعي", basePrice: 2400 },
      { slug: "hand-soap", nameAr: "صابون أيدي صناعي", basePrice: 1600 },
      { slug: "tanks", nameAr: "منظف خزانات", basePrice: 2000 },
    ],
  },
];

const scents = [
  { key: "oud", label: "عود" },
  { key: "lavender", label: "لافندر" },
  { key: "lemon", label: "ليمون" },
];

const sizes = [
  { key: "small", factor: 1, stock: 120 },
  { key: "medium", factor: 1.6, stock: 80 },
  { key: "large", factor: 3, stock: 45 },
  { key: "carton", factor: 9, stock: 20 },
];

const round = (value: number, step: number) => Math.round(value / step) * step;

async function seedCatalog() {
  for (const [index, cat] of categories.entries()) {
    const category = await db.category.upsert({
      where: { slug: cat.slug },
      update: { nameAr: cat.nameAr, nameEn: cat.nameEn, tagline: cat.tagline, icon: cat.icon, position: index },
      create: {
        slug: cat.slug,
        nameAr: cat.nameAr,
        nameEn: cat.nameEn,
        tagline: cat.tagline,
        icon: cat.icon,
        position: index,
      },
    });

    for (const [subIndex, sub] of cat.subs.entries()) {
      const wholesaleOnly = cat.slug === "institutional";
      const productSlug = `${cat.slug}-${sub.slug}`;
      const product = await db.product.upsert({
        where: { slug: productSlug },
        update: { nameAr: sub.nameAr, wholesaleOnly, isActive: true },
        create: {
          slug: productSlug,
          subcategory: {
            connectOrCreate: {
              where: { categoryId_slug: { categoryId: category.id, slug: sub.slug } },
              create: { categoryId: category.id, slug: sub.slug, nameAr: sub.nameAr, position: subIndex },
            },
          },
          nameAr: sub.nameAr,
          shortDesc: `${sub.nameAr} من مصنع راحتك بجودة ثابتة وتركيز فعّال.`,
          description:
            "تركيبة مصنعة في مصنع راحتك تحت إشراف فني، مناسبة للاستخدام اليومي، برائحة تدوم ونتيجة تنظيف واضحة.",
          usage: "يُخفف حسب نوع الاستخدام، ويُستخدم على السطح ثم يُشطف أو يُمسح حسب التعليمات.",
          ingredients: "ماء منقى، مواد فعالة سطحياً، عطر، عامل حافظة، صبغة آمنة.",
          wholesaleOnly,
          position: subIndex,
          variants: {
            create: sizes.map((size) => {
              const retail = round(sub.basePrice * size.factor, 50);
              return {
                size: size.key,
                scent: null,
                sku: `${productSlug}-${size.key}`.toUpperCase(),
                retailPrice: retail,
                wholesalePrice: wholesaleOnly ? retail : round(retail * 0.8, 50),
                stock: size.stock,
              };
            }),
          },
        },
      });

      if (subIndex === 0) {
        for (const scent of scents) {
          await db.product.upsert({
            where: { slug: `${productSlug}-${scent.key}` },
            update: {},
            create: {
              slug: `${productSlug}-${scent.key}`,
              nameAr: `${sub.nameAr} برائحة ${scent.label}`,
              shortDesc: `${sub.nameAr} برائحة ${scent.label}، تعبئة مصنع راحتك.`,
              description: "منتج معطر برائحة تدوم، مناسب للاستخدام اليومي في المنزل والمنشآت.",
              usage: "يُستخدم مباشرة أو بعد التخفيف حسب نوع السطح.",
              ingredients: "ماء منقى، مواد فعالة سطحياً، عطر، عامل حافظة.",
              wholesaleOnly,
              subcategory: { connect: { categoryId_slug: { categoryId: category.id, slug: sub.slug } } },
              variants: {
                create: sizes.slice(0, 3).map((size) => {
                  const retail = round(sub.basePrice * size.factor * 1.1, 50);
                  return {
                    size: size.key,
                    scent: scent.key,
                    sku: `${productSlug}-${scent.key}-${size.key}`.toUpperCase(),
                    retailPrice: retail,
                    wholesalePrice: wholesaleOnly ? retail : round(retail * 0.8, 50),
                    stock: size.stock,
                  };
                }),
              },
            },
          });
        }
      }
    }
  }
}

const packages = [
  {
    slug: "home-package",
    nameAr: "باقة بيت راحتك",
    audience: "home",
    price: 9900,
    comparePrice: 11800,
    subscriptionPrice: 8900,
    description: "تغطية شهر كامل لبيت من 4 إلى 5 أشخاص: صابون سائل وعبوة ثانية برائحة العود، مع صابون صلب ومعقمات شخصية، ومنظفات المطبخ والحمام والأرضيات وملمع الزجاج ومطهر أسطح.",
  },
  {
    slug: "school-package",
    nameAr: "باقة مدرسة راحتك",
    audience: "school",
    price: 44900,
    comparePrice: 52000,
    subscriptionPrice: 39900,
    description: "نظافة المدرسة بالجملة: 4 كراتين صابون سائل و4 كراتين معقم أرضيات سعة 5 لتر، مع كرتون منظف حمامات — تكفي الاستخدام اليومي في الفصول والمرافق.",
  },
  {
    slug: "mosque-package",
    nameAr: "باقة مسجد راحتك",
    audience: "mosque",
    price: 19900,
    comparePrice: 24000,
    description: "احتياج المسجد الأسبوعي: صابون سائل ومعقم ومنظف أرضيات، معطر للملابس، ومنظف للحمامات ودورات المياه.",
  },
  {
    slug: "hotel-package",
    nameAr: "باقة فندق ومطعم راحتك",
    audience: "hotel",
    price: 34900,
    comparePrice: 41000,
    description: "تجهيز الغرف والمطعم: 24 شامبو وبلسم و24 صابون صلب بمقاسات الضيوف، مع مزيل شحوم ومنظف مطابخ للقسم التشغيلي ومعقم للجو.",
  },
  {
    slug: "car-package",
    nameAr: "باقة سيارة راحتك",
    audience: "car",
    price: 5900,
    comparePrice: 7200,
    description: "عناية كاملة بالسيارة: شامبو غسيل، ملمع كفرات، منظف داخلية ومعطر — تكفي عدة غسلات.",
  },
];

async function seedPackages() {
  for (const [index, item] of packages.entries()) {
    await db.package.upsert({
      where: { slug: item.slug },
      update: { price: item.price, comparePrice: item.comparePrice, description: item.description },
      create: { ...item, position: index, isActive: true },
    });
  }
}

// A fresh copy of the database should still show real package contents
const packageContents: Record<string, { slug: string; size: string; qty: number }[]> = {
  "home-package": [
    { slug: "personal-care-liquid-soap", size: "small", qty: 4 },
    { slug: "personal-care-liquid-soap-oud", size: "small", qty: 4 },
    { slug: "personal-care-bar-soap", size: "small", qty: 1 },
    { slug: "home-cleaning-dishes", size: "small", qty: 1 },
    { slug: "home-cleaning-floors", size: "small", qty: 1 },
    { slug: "home-cleaning-bathroom", size: "small", qty: 1 },
    { slug: "home-cleaning-glass", size: "small", qty: 1 },
    { slug: "disinfectants-surface", size: "small", qty: 1 },
    { slug: "personal-care-sanitizers", size: "small", qty: 1 },
  ],
  "school-package": [
    { slug: "personal-care-liquid-soap", size: "carton", qty: 4 },
    { slug: "disinfectants-floor", size: "carton", qty: 4 },
    { slug: "home-cleaning-bathroom", size: "carton", qty: 1 },
  ],
  "mosque-package": [
    { slug: "laundry-freshener", size: "small", qty: 2 },
    { slug: "home-cleaning-floors", size: "small", qty: 2 },
    { slug: "personal-care-liquid-soap", size: "small", qty: 2 },
    { slug: "disinfectants-floor", size: "small", qty: 2 },
    { slug: "home-cleaning-bathroom", size: "small", qty: 1 },
  ],
  "hotel-package": [
    { slug: "personal-care-shampoo", size: "small", qty: 24 },
    { slug: "personal-care-bar-soap", size: "small", qty: 24 },
    { slug: "home-cleaning-kitchen", size: "small", qty: 2 },
    { slug: "industrial-degreaser", size: "small", qty: 2 },
    { slug: "disinfectants-air", size: "small", qty: 2 },
  ],
  "car-package": [
    { slug: "car-care-shampoo", size: "small", qty: 1 },
    { slug: "car-care-tire-shine", size: "small", qty: 1 },
    { slug: "car-care-interior", size: "small", qty: 1 },
    { slug: "car-care-freshener", size: "small", qty: 1 },
  ],
};

async function seedPackageItems() {
  for (const [packageSlug, lines] of Object.entries(packageContents)) {
    const pkg = await db.package.findUnique({ where: { slug: packageSlug }, select: { id: true } });
    if (!pkg) continue;

    const filled = await db.packageItem.count({ where: { packageId: pkg.id } });
    if (filled > 0) continue;

    for (const line of lines) {
      const variant = await db.variant.findFirst({
        where: { size: line.size, product: { slug: line.slug } },
        select: { id: true, productId: true },
      });
      if (!variant) continue;

      await db.packageItem.create({
        data: { packageId: pkg.id, variantId: variant.id, productId: variant.productId, qty: line.qty },
      });
    }
  }
}

const sections = [
  {
    key: "hero",
    type: "hero",
    payload: {
      title: "راحتك للتشغيل والصيانة",
      subtitle: "نظافة تريحك.. وصيانة تريح بالك",
      primaryCta: { label: "تسوق الآن", href: "/shop" },
      secondaryCta: { label: "اطلب خدمة نظافة", href: "/services" },
    },
  },
  {
    key: "entries",
    type: "entries",
    payload: {
      items: [
        { title: "مصنع المنظفات", href: "/shop", icon: "factory" },
        { title: "التشغيل والصيانة", href: "/services", icon: "wrench" },
        { title: "عروض الجملة", href: "/wholesale", icon: "package" },
      ],
    },
  },
  {
    key: "why-us",
    type: "features",
    payload: {
      title: "لماذا راحتك؟",
      items: [
        { title: "جودة سعودية", text: "تصنيع محلي تحت إشراف فني ومعايير ثابتة." },
        { title: "أسعار جملة", text: "أسعار خاصة للمدارس والفنادق والمساجد." },
        { title: "توصيل سريع", text: "توصيل داخل الرياض وشحن لكل مناطق المملكة." },
      ],
    },
  },
];

const faqs = [
  { question: "هل المنتجات مرخصة من الغذاء والدواء؟", answer: "نعم، كل منتجاتنا مسجلة ولها تراخيص سارية، وتجد صور الشهادات في صفحة الجودة." },
  { question: "ما الحد الأدنى لطلب الجملة؟", answer: "الحد الأدنى 10 كراتين، وأسعار الجملة تظهر بعد اعتماد حساب الشركة." },
  { question: "كم مدة التوصيل داخل الرياض؟", answer: "من 1 إلى 2 يوم عمل، وخارج الرياض من 2 إلى 4 أيام حسب المنطقة." },
  { question: "هل يوجد ضمان على المنتجات؟", answer: "نعم، إذا لم يعجبك المنتج نرجع لك المبلغ خلال 7 أيام من الاستلام." },
];

async function seedContent() {
  const home = await db.contentPage.upsert({
    where: { slug: "home" },
    update: { title: "الرئيسية" },
    create: { slug: "home", title: "الرئيسية", status: "published" },
  });

  for (const [index, section] of sections.entries()) {
    await db.section.upsert({
      where: { pageSlug_key: { pageSlug: home.slug, key: section.key } },
      update: { payload: section.payload, type: section.type },
      create: { pageSlug: home.slug, key: section.key, type: section.type, payload: section.payload, position: index },
    });
  }

  for (const [index, faq] of faqs.entries()) {
    const exists = await db.faq.findFirst({ where: { question: faq.question } });
    if (!exists) await db.faq.create({ data: { ...faq, scope: "general", position: index } });
  }

  const settings = [
    { key: "contact.phone", value: "0555555555", group: "contact" },
    { key: "contact.whatsapp", value: "966500000000", group: "contact" },
    { key: "contact.email", value: "info@rahtk.sa", group: "contact" },
    { key: "contact.address", value: "الرياض، المملكة العربية السعودية", group: "contact" },
    { key: "commerce.returnDays", value: 7, group: "commerce" },
    { key: "commerce.pointsPerSar", value: 1, group: "commerce" },
  ];

  for (const setting of settings) {
    await db.setting.upsert({
      where: { key: setting.key },
      update: { value: setting.value },
      create: setting,
    });
  }

  const testimonials = [
    { name: "مدرسة الرواد", role: "مدرسة", quote: "التوريد منتظم والأسعار ثابتة، وخدمة النظافة وفّرت علينا متابعة يومية." },
    { name: "أم عبدالله", role: "عميلة", quote: "الباقة الشهرية تكفيني وأطلب مرة واحدة، والريحة تدوم فعلاً." },
    { name: "فندق النخيل", role: "فندق", quote: "منتجات الفنادق الصغيرة وصلت بجودة جيدة وسعر مناسب." },
  ];

  for (const [index, item] of testimonials.entries()) {
    const exists = await db.testimonial.findFirst({ where: { name: item.name } });
    if (!exists) await db.testimonial.create({ data: { ...item, position: index } });
  }
}

async function seedAdmin() {
  const passwordHash = await bcrypt.hash("rahtk1234", 10);
  await db.user.upsert({
    where: { email: "admin@rahtk.sa" },
    update: { role: "admin", passwordHash, name: "مدير راحتك", phone: "0500000000" },
    create: { name: "مدير راحتك", email: "admin@rahtk.sa", phone: "0500000000", passwordHash, role: "admin" },
  });

  // Demo customer account for reviewing the storefront as a normal user.
  await db.user.upsert({
    where: { email: "customer@rahtk.sa" },
    update: { role: "customer", passwordHash: await bcrypt.hash("rahtk1234", 10), name: "عميل راحتك", phone: "0500000001" },
    create: {
      name: "عميل راحتك",
      email: "customer@rahtk.sa",
      phone: "0500000001",
      passwordHash: await bcrypt.hash("rahtk1234", 10),
      role: "customer",
    },
  });
}

async function main() {
  await seedCatalog();
  await seedPackages();
  await seedPackageItems();
  await seedContent();
  await seedAdmin();
  const counts = {
    categories: await db.category.count(),
    products: await db.product.count(),
    variants: await db.variant.count(),
    packages: await db.package.count(),
  };
  console.log("seed done", counts);
}

main()
  .catch((error) => {
    console.error(error);
    process.exit(1);
  })
  .finally(() => db.$disconnect());
