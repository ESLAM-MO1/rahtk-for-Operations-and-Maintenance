class SiteService {
  const SiteService({
    required this.title,
    required this.tagline,
    required this.intro,
    required this.icon,
    required this.bullets,
    required this.image,
  });
  final String title;
  final String tagline;
  final String intro;
  final String icon;
  final List<String> bullets;
  final String image;
}

class SitePackage {
  const SitePackage({
    required this.name,
    required this.audience,
    required this.description,
    required this.price,
    required this.image,
    required this.oldPrice,
    required this.contents,
  });
  final String name;
  final String audience;
  final String description;
  final String price;
  final String image;
  final String oldPrice;
  final String contents;
}

class SiteProduct {
  const SiteProduct({
    required this.name,
    required this.category,
    required this.price,
    required this.image,
  });
  final String name;
  final String category;
  final String price;
  final String image;
}

class SiteCategory {
  const SiteCategory({
    required this.name,
    required this.tagline,
    required this.image,
  });
  final String name;
  final String tagline;
  final String image;
}

class SiteBrand {
  const SiteBrand({required this.name, required this.image});
  final String name;
  final String image;
}

class SiteStat {
  const SiteStat({required this.value, required this.label});
  final String value;
  final String label;
}

class SiteTrust {
  const SiteTrust({required this.title, required this.text});
  final String title;
  final String text;
}

class SiteReview {
  const SiteReview({
    required this.name,
    required this.role,
    required this.quote,
  });
  final String name;
  final String role;
  final String quote;
}

class FaqEntry {
  const FaqEntry({required this.question, required this.answer});
  final String question;
  final String answer;
}

class JobEntry {
  const JobEntry({
    required this.title,
    required this.department,
    required this.city,
    required this.type,
    required this.salary,
    required this.description,
    required this.requirements,
  });
  final String title;
  final String department;
  final String city;
  final String type;
  final String salary;
  final String description;
  final String requirements;
}

class CourseEntry {
  const CourseEntry({
    required this.title,
    required this.category,
    required this.duration,
    required this.mode,
    required this.seats,
    required this.venue,
    required this.price,
    required this.description,
  });
  final String title;
  final String category;
  final String duration;
  final String mode;
  final String seats;
  final String venue;
  final String price;
  final String description;
}

abstract final class SiteData {
  static const String siteUrl = 'https://rahatk.sa';
  static const String baseUrl = siteUrl;
  static const String logo = 'assets/brand/logo.png';
  static const String heroImage = 'assets/brand/hero-delivery.webp';
  static const String servicesImage = 'assets/brand/services-banner.webp';
  static const String factoryImage = 'assets/brand/factory-illustration.webp';
  static const String factoryBanner = 'assets/brand/factory-banner.webp';
  static const String visionImage = 'assets/brand/vision2030.png';
  static const String productLogo =
      'assets/products/1acf7735-2060-4a3e-8a4d-7a798ca75cf3.png';
  static const String profilePdf = '$siteUrl/rahtk-profile.pdf';
  static const String whatsapp = 'https://wa.me/966500000000';
  static const String email = 'info@rahtk.sa';
  static const String phone = '+966500000000';

  static const String heroTitle = 'نظافة تريحك.. وصيانة تريح بالك';
  static const String heroDescription =
      'من منظفات مصنعة بجودة ثابتة إلى فريق تشغيل وصيانة يوصلك في وقتك. سعر المفرد للبيت وسعر الكرتون للمدارس والمنشآت، بفاتورة واحدة ومشرف مسؤول.';
  static const String factoryBadge = 'مصنع سعودي معتمد';

  static const List<SiteStat> siteStats = <SiteStat>[
    SiteStat(value: '+١٢', label: 'سنة في التصنيع والتشغيل'),
    SiteStat(value: '+٤٠٠', label: 'منشأة ومدرسة تخدمها راحتك'),
    SiteStat(value: '٨', label: 'أقسام منتجات وشعبة جملة'),
    SiteStat(value: '٧ أيام', label: 'ضمان استرجاع على كل طلب'),
  ];

  static const List<SiteTrust> trustItems = <SiteTrust>[
    SiteTrust(
      title: 'تصنيع مرخّص',
      text: 'منتجات مسجّلة في هيئة الغذاء والدواء',
    ),
    SiteTrust(title: 'مواد آمنة', text: 'تركيبات مطابقة للمواصفات السعودية'),
    SiteTrust(
      title: 'رقابة على كل دفعة',
      text: 'فحص قبل التغليف وتتبّع لكل رقم تشغيلة',
    ),
  ];

  static const List<SiteBrand> ecosystem = <SiteBrand>[
    SiteBrand(name: 'راحتك', image: logo),
    SiteBrand(name: 'أكاديمية راحتك', image: 'assets/brand/logo-academy.png'),
    SiteBrand(name: 'نظافة راحتك', image: 'assets/brand/logo-clean.png'),
    SiteBrand(name: 'فاتورة راحتك', image: 'assets/brand/logo-fatoora.png'),
    SiteBrand(name: 'إنجاز راحتك', image: 'assets/brand/logo-injaza.png'),
    SiteBrand(name: 'مزاد راحتك', image: 'assets/brand/logo-mzadr.png'),
    SiteBrand(name: 'شحن راحتك', image: 'assets/brand/logo-shipping.png'),
    SiteBrand(name: 'رؤية 2030', image: visionImage),
  ];

  static const List<SiteReview> reviews = <SiteReview>[
    SiteReview(
      name: 'مدرسة الرواد',
      role: 'مدرسة',
      quote:
          'التوريد منتظم والأسعار ثابتة، وخدمة النظافة وفّرت علينا متابعة يومية.',
    ),
    SiteReview(
      name: 'أم عبدالله',
      role: 'عميلة',
      quote: 'الباقة الشهرية تكفيني وأطلب مرة واحدة، والريحة تدوم فعلاً.',
    ),
    SiteReview(
      name: 'فندق النخيل',
      role: 'فندق',
      quote: 'منتجات الفنادق الصغيرة وصلت بجودة جيدة وسعر مناسب.',
    ),
  ];

  static const List<SiteService> services = <SiteService>[
    SiteService(
      title: 'عمال نظافة للمنشآت',
      tagline: 'فريق مقيم أو زيارات مجدولة',
      intro:
          'نوفر عمالة نظافة مدرّبة للمدارس والشركات والمساجد والفنادق، بعقود شهرية أو سنوية، مع مشرف مسؤول ومتابعة يومية.',
      icon: 'cleaning',
      image: 'assets/brand/logo-clean.png',
      bullets: <String>[
        'عمالة نظامية مؤمّن عليها',
        'مشرف متابعة وخطة تنظيف مكتوبة',
        'مواد تنظيف من مصنعنا',
        'بديل فوري عند الغياب',
      ],
    ),
    SiteService(
      title: 'صيانة عامة',
      tagline: 'سباكة وكهرباء وتكييف',
      intro:
          'فريق صيانة يغطي الأعطال اليومية والوقائية: سباكة، كهرباء، تكييف، وأعمال دهان بسيطة، بزيارات حسب العقد.',
      icon: 'maintenance',
      image: 'assets/brand/hero-delivery.webp',
      bullets: <String>[
        'فنيون معتمدون',
        'استجابة خلال 24 ساعة',
        'قطع غيار أصلية',
        'تقرير لكل زيارة',
      ],
    ),
    SiteService(
      title: 'تنظيف عميق',
      tagline: 'خزانات، سجاد، وواجهات',
      intro:
          'تنظيف وتعقيم شامل للخزانات والسجاد والكنب والواجهات الزجاجية، بمواد معتمدة وفريق متخصص.',
      icon: 'deep',
      image: 'assets/brand/services-banner.webp',
      bullets: <String>[
        'تعقيم خزانات مع شهادة',
        'غسيل سجاد وكنب بالبخار',
        'تنظيف واجهات زجاج وكلادينج',
        'تصوير قبل وبعد',
      ],
    ),
  ];

  static const List<SitePackage> packages = <SitePackage>[
    SitePackage(
      name: 'باقة بيت راحتك',
      audience: 'للمنازل والشقق',
      description:
          'تغطية شهر كامل لبيت من 4 إلى 5 أشخاص: صابون سائل وعبوة ثانية برائحة العود، مع صابون صلب ومعقمات شخصية، ومنظفات المطبخ والحمام والأرضيات وملمع الزجاج ومطهر أسطح.',
      price: '99 ر.س',
      oldPrice: '118 ر.س',
      contents: '١٠ منتجات',
      image: 'assets/brand/pkg-home.webp',
    ),
    SitePackage(
      name: 'باقة مدرسة راحتك',
      audience: 'للمدارس والروضات',
      description:
          'نظافة المدرسة بالجملة: 4 كراتين صابون سائل و4 كراتين معقم أرضيات سعة 5 لتر، مع كرتون منظف حمامات — تكفي الاستخدام اليومي في الفصول والمرافق.',
      price: '449 ر.س',
      oldPrice: '520 ر.س',
      contents: '٩ كراتين',
      image: 'assets/brand/pkg-school.webp',
    ),
    SitePackage(
      name: 'باقة مسجد راحتك',
      audience: 'للمساجد والمصليات',
      description:
          'احتياج المسجد الأسبوعي: صابون سائل ومعقم ومنظف أرضيات، معطر للملابس، ومنظف للحمامات ودورات المياه.',
      price: '199 ر.س',
      oldPrice: '240 ر.س',
      contents: '٦ منتجات',
      image: 'assets/brand/pkg-mosque.webp',
    ),
    SitePackage(
      name: 'باقة فندق ومطعم راحتك',
      audience: 'للفنادق والمطاعم',
      description:
          'تجهيز الغرف والمطعم: 24 شامبو وبلسم و24 صابون صلب بمقاسات الضيوف، مع مزيل شحوم ومنظف مطابخ للقسم التشغيلي ومعقم للجو.',
      price: '349 ر.س',
      oldPrice: '410 ر.س',
      contents: '٢٩ منتجاً',
      image: 'assets/brand/pkg-hotel.webp',
    ),
    SitePackage(
      name: 'باقة سيارة راحتك',
      audience: 'للعناية بالسيارات',
      description:
          'عناية كاملة بالسيارة: شامبو غسيل، ملمع كفرات، منظف داخلية ومعطر — تكفي عدة غسلات.',
      price: '59 ر.س',
      oldPrice: '72 ر.س',
      contents: '٤ منتجات',
      image: 'assets/brand/pkg-car.webp',
    ),
  ];

  static const List<SiteProduct> bestSellers = <SiteProduct>[
    SiteProduct(
      name: 'صابون سائل',
      category: 'العناية الشخصية',
      price: '12 ر.س',
      image: 'assets/brand/pkg-home.webp',
    ),
    SiteProduct(
      name: 'شامبو وبلسم',
      category: 'العناية الشخصية',
      price: '15 ر.س',
      image: 'assets/brand/pkg-hotel.webp',
    ),
    SiteProduct(
      name: 'مطهرات أسطح',
      category: 'المطهرات والمعقمات',
      price: '11 ر.س',
      image: 'assets/brand/pkg-mosque.webp',
    ),
    SiteProduct(
      name: 'صابون غسيل',
      category: 'غسيل الملابس',
      price: '13 ر.س',
      image: 'assets/brand/pkg-home.webp',
    ),
    SiteProduct(
      name: 'منظف أطباق',
      category: 'نظافة المنزل',
      price: '10 ر.س',
      image: 'assets/brand/pkg-home.webp',
    ),
    SiteProduct(
      name: 'شامبو سيارات',
      category: 'العناية بالسيارات',
      price: '13 ر.س',
      image: 'assets/brand/pkg-car.webp',
    ),
    SiteProduct(
      name: 'للمدارس',
      category: 'النظافة المؤسسية',
      price: '180 ر.س',
      image: 'assets/brand/pkg-school.webp',
    ),
    SiteProduct(
      name: 'منظف مصانع',
      category: 'الصناعي والثقيل',
      price: '22 ر.س',
      image: 'assets/brand/factory-banner.webp',
    ),
  ];

  static const List<SiteCategory> shopCategories = <SiteCategory>[
    SiteCategory(
      name: 'العناية الشخصية',
      tagline: 'صابون وشامبو ومعقمات للاستخدام اليومي',
      image: 'assets/brand/pkg-home.webp',
    ),
    SiteCategory(
      name: 'المطهرات والمعقمات',
      tagline: 'تعقيم معتمد للأسطح والأرضيات والهواء',
      image: 'assets/brand/pkg-mosque.webp',
    ),
    SiteCategory(
      name: 'غسيل الملابس',
      tagline: 'غسيل ومنعم ومزيلات بقع بروائح ثابتة',
      image: 'assets/brand/pkg-home.webp',
    ),
    SiteCategory(
      name: 'نظافة المنزل',
      tagline: 'منظفات كل ركن في البيت',
      image: 'assets/brand/pkg-home.webp',
    ),
    SiteCategory(
      name: 'قاتل الحشرات',
      tagline: 'حلول آمنة وفعالة للحشرات الزاحفة والطائرة',
      image: 'assets/brand/pkg-home.webp',
    ),
    SiteCategory(
      name: 'النظافة المؤسسية',
      tagline: 'أسعار جملة بالكرتون للمدارس والمستشفيات والفنادق',
      image: 'assets/brand/pkg-school.webp',
    ),
    SiteCategory(
      name: 'العناية بالسيارات',
      tagline: 'شامبو وملمع ومنظف داخلية',
      image: 'assets/brand/pkg-car.webp',
    ),
    SiteCategory(
      name: 'الصناعي والثقيل',
      tagline: 'منظفات مصانع ومزيلات شحوم للاستخدام الشاق',
      image: 'assets/brand/factory-banner.webp',
    ),
  ];

  static const List<String> categories = <String>[
    'العناية الشخصية',
    'المطهرات والمعقمات',
    'غسيل الملابس',
    'نظافة المنزل',
    'قاتل الحشرات',
    'النظافة المؤسسية',
    'العناية بالسيارات',
    'الصناعي والثقيل',
  ];

  static const List<String> stats = <String>[
    '+١٢ سنة في التصنيع والتشغيل',
    '+٤٠٠ منشأة ومدرسة تخدمها راحتك',
    '٨ أقسام منتجات وشعبة جملة',
    '٧ أيام ضمان استرجاع على كل طلب',
  ];

  static const List<String> sectors = <String>[
    'مدارس',
    'مستشفيات',
    'مساجد',
    'فنادق',
    'مطاعم',
    'شركات',
    'منازل',
  ];

  static const List<FaqEntry> faqs = <FaqEntry>[
    FaqEntry(
      question: 'ما هي راحتك للتشغيل والصيانة؟',
      answer:
          'راحتك للتشغيل والصيانة هي الذراع التشغيلي لمنظومة راحتك. نقدم التشغيل والصيانة والنظافة للبيوت والمدارس والمساجد والمنشآت، بفريق جاهز، ومشرف مسؤول، وفاتورة واحدة واضحة.',
    ),
    FaqEntry(
      question: 'ما هي الخدمات التي تقدمونها؟',
      answer:
          'تشغيل وصيانة عامة، نظافة المنزل، نظافة مؤسسية، تنظيف خزانات وسجاد، العناية بالسيارات، مكافحة الحشرات، وتوريد منتجات النظافة.',
    ),
    FaqEntry(
      question: 'من تخدمون؟',
      answer:
          'نخدم البيوت، المدارس، المساجد، المنشآت، المكاتب، الاستراحات، والمتاجر.',
    ),
    FaqEntry(
      question: 'هل تخدمون المدارس فقط أم البيوت أيضاً؟',
      answer:
          'نخدم الاثنين. عندنا خدمة مفرد للبيت، وخدمة جملة وعقود للمدارس والمنشآت.',
    ),
    FaqEntry(
      question: 'ما هي منتجات متجر راحتك؟',
      answer:
          'العناية الشخصية، المطهرات والمعقمات، غسيل الملابس، نظافة المنزل، قاتل الحشرات، النظافة المؤسسية، العناية بالسيارات.',
    ),
    FaqEntry(
      question: 'هل منتجاتكم من مصنعكم؟',
      answer:
          'نعم. منتجاتنا من مصنعنا بالرياض، بجودة ثابتة على كل كرتون، وبسعر المصنع.',
    ),
    FaqEntry(
      question: 'ما الفرق بين سعر المفرد وسعر الجملة؟',
      answer:
          'سعر المفرد للبيت، وسعر الجملة للمدارس والمنشآت والكميات الكبيرة.',
    ),
    FaqEntry(
      question: 'هل الأسعار تشمل ضريبة القيمة المضافة؟',
      answer: 'نعم. جميع الأسعار في المتجر تشمل ضريبة القيمة المضافة.',
    ),
    FaqEntry(
      question: 'كيف أطلب من المتجر؟',
      answer:
          'ادخل على راحتك للتشغيل والصيانة، اختر المنتجات، أضفها للسلة، وأتمم الطلب.',
    ),
    FaqEntry(
      question: 'كيف أطلب خدمة تشغيل وصيانة؟',
      answer: 'من الموقع اضغط: اطلب عرض سعر، أو تواصل معنا عبر واتساب.',
    ),
    FaqEntry(
      question: 'هل يوجد توصيل؟',
      answer:
          'نعم. توصيل سريع داخل الرياض وخارجها، للبيت والمدارس والمنشآت والمساجد.',
    ),
    FaqEntry(
      question: 'كم يستغرق التوصيل؟',
      answer:
          'داخل الرياض توصيل سريع، وخارج الرياض حسب المدينة وشركة الشحن. ونبلغك بوقت التوصيل قبل تأكيد الطلب.',
    ),
    FaqEntry(
      question: 'ما هي طرق الدفع؟',
      answer: 'مدى، Visa، Mastercard، تحويل بنكي، الدفع عند الاستلام.',
    ),
    FaqEntry(
      question: 'هل أستطيع الدفع عند الاستلام؟',
      answer: 'نعم. الدفع عند الاستلام متاح للطلبات داخل نطاق التغطية.',
    ),
    FaqEntry(
      question: 'هل يوجد عقد تشغيل وصيانة شهري أو سنوي؟',
      answer:
          'نعم. نوفر عقود بعقد واحد، وفريق جاهز، ومتابعة مستمرة، تناسب المدارس والمنشآت والمساجد.',
    ),
    FaqEntry(
      question: 'ماذا يشمل عقد التشغيل والصيانة؟',
      answer:
          'يشمل النظافة والتشغيل والصيانة الدورية، وفريق ثابت، ومشرف مسؤول، وفاتورة واحدة، وتقارير متابعة.',
    ),
    FaqEntry(
      question: 'هل يوجد مشرف مسؤول عن الخدمة؟',
      answer:
          'نعم. كل خدمة لها مشرف مسؤول، يتابع الفريق ويتأكد من الجودة قبل التسليم.',
    ),
    FaqEntry(
      question: 'هل الفريق مدرب؟',
      answer:
          'نعم. فريقنا مدرب ومؤهل عبر أكاديمية راحتك، بعلم ومنهج وأخلاق مهنة.',
    ),
    FaqEntry(
      question: 'هل توفرون مواد وأدوات النظافة؟',
      answer:
          'نعم. نوفر المواد والأدوات من مصنعنا، أو نستخدم مواد العميل حسب الاتفاق في العقد.',
    ),
    FaqEntry(
      question: 'هل تقدمون خدمة تنظيف الخزانات؟',
      answer: 'نعم. تنظيف وتعقيم الخزانات بمواد معتمدة وفريق متخصص.',
    ),
    FaqEntry(
      question: 'هل تقدمون خدمة تنظيف السجاد؟',
      answer: 'نعم. تنظيف سجاد بمواد آمنة ومناسبة للمدارس والمساجد والبيوت.',
    ),
    FaqEntry(
      question: 'هل تقدمون مكافحة الحشرات؟',
      answer: 'نعم. مكافحة حشرات آمنة للبيوت والمدارس والمنشآت، بمواد معتمدة.',
    ),
    FaqEntry(
      question: 'هل تقدمون خدمة العناية بالسيارات؟',
      answer: 'نعم. منتجات وخدمات العناية بالسيارات، للغسيل والتنظيف والحماية.',
    ),
    FaqEntry(
      question: 'هل يوجد ضمان على الخدمة؟',
      answer:
          'نعم. إذا كان هناك أي ملاحظة، نعيد المعالجة ونصححها، لأن وعدنا: راحتك أولاً.',
    ),
    FaqEntry(
      question: 'هل أستطيع تعديل أو إلغاء طلبي؟',
      answer: 'نعم. تواصل معنا قبل تجهيز الطلب وشحنه، ونعدل أو نلغي لك الطلب.',
    ),
    FaqEntry(
      question: 'هل أستطيع استرجاع المنتج؟',
      answer:
          'نعم، حسب سياسة الاسترجاع. إذا كان المنتج بحالته الأصلية ولم يُستخدم، تواصل معنا ونخدمك.',
    ),
    FaqEntry(
      question: 'هل يوجد حد أدنى للطلب بالجملة؟',
      answer:
          'نعم. طلب الجملة يكون بالكرتون أو بالكميات المحددة في المتجر، ونعطيك سعر جملة خاص.',
    ),
    FaqEntry(
      question: 'هل تتعاملون مع الجهات الحكومية والخاصة؟',
      answer:
          'نعم. نتعامل مع المدارس الحكومية والخاصة، والمساجد، والمنشآت الحكومية والخاصة، بعقود وفواتير رسمية.',
    ),
    FaqEntry(
      question: 'كيف أتابع طلبي؟',
      answer:
          'من حسابك في الموقع، أو من الواتساب، ونرسل لك تحديثات الطلب والتوصيل.',
    ),
    FaqEntry(
      question: 'كيف أتواصل معكم؟',
      answer:
          'الموقع: راحتك للتشغيل والصيانة. الواتساب متاح للتواصل الفوري، والبريد: info@rahtk.sa.',
    ),
  ];

  static const List<JobEntry> jobs = <JobEntry>[
    JobEntry(
      title: 'عامل نظافة للمنشآت',
      department: 'التشغيل',
      city: 'الرياض',
      type: 'دوام كامل',
      salary: 'حسب الخبرة',
      description:
          'الانضمام إلى فرق النظافة في المدارس والمنشآت، مع تدريب على خطة العمل ومواد التنظيف.',
      requirements: 'خبرة في النظافة أو الرغبة في التعلّم، والالتزام بالدوام.',
    ),
    JobEntry(
      title: 'فني صيانة عامة',
      department: 'الصيانة',
      city: 'الرياض',
      type: 'دوام كامل',
      salary: 'حسب الخبرة',
      description:
          'متابعة أعمال السباكة والكهرباء والتكييف ضمن عقود التشغيل والصيانة.',
      requirements:
          'خبرة في أحد التخصصات، والقدرة على قراءة التقارير والالتزام بالزيارات.',
    ),
    JobEntry(
      title: 'مشرف مواقع',
      department: 'الإشراف',
      city: 'الرياض والمنطقة الوسطى',
      type: 'عقد خدمات',
      salary: 'حسب العقد',
      description:
          'متابعة الفرق في المواقع، والتأكد من جودة التنفيذ وكتابة تقارير الزيارة.',
      requirements: 'خبرة إشرافية سابقة، ومهارات تواصل وتنظيم.',
    ),
  ];

  static const List<CourseEntry> courses = <CourseEntry>[
    CourseEntry(
      title: 'أساسيات النظافة المهنية',
      category: 'فني',
      duration: '٦ ساعات',
      mode: 'حضوري',
      seats: '١٢ مقعد',
      venue: 'الرياض',
      price: 'مجانية',
      description: 'تعريف بالمواد والمعدات وخطوات التنظيف اليومي والعميق.',
    ),
    CourseEntry(
      title: 'السلامة والصحة المهنية',
      category: 'السلامة والصحة المهنية',
      duration: '٤ ساعات',
      mode: 'عبر الإنترنت',
      seats: '٢٠ مقعد',
      venue: 'عن بُعد',
      price: 'مجانية',
      description:
          'إرشادات السلامة أثناء استخدام المنظفات والمعدات في مواقع العمل.',
    ),
    CourseEntry(
      title: 'إدارة فرق التشغيل',
      category: 'إداري',
      duration: '٨ ساعات',
      mode: 'هجين',
      seats: '٨ مقاعد',
      venue: 'الرياض',
      price: '٢٩٠ ر.س',
      description: 'تخطيط الفرق، متابعة الأداء، وكتابة تقارير الزيارات.',
    ),
  ];
}
