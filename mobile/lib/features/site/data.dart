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

String _riyal(Object? value) {
  final num amount = value is num ? value : num.tryParse(value.toString()) ?? 0;
  final double riyals = amount / 100;
  final String formatted = riyals == riyals.roundToDouble()
      ? riyals.toStringAsFixed(0)
      : riyals.toStringAsFixed(2);
  return '$formatted ر.س';
}

String _text(Object? value, [String fallback = '']) {
  return value is String && value.trim().isNotEmpty ? value : fallback;
}

String _localImage(Object? value) {
  final String name = _text(value).split('/').last;
  if (name.startsWith('pkg-') || name == 'factory-banner.webp') {
    return 'assets/brand/$name';
  }
  return 'assets/brand/pkg-home.webp';
}

String _audienceLabel(String audience) {
  switch (audience) {
    case 'school':
      return 'للمدارس والروضات';
    case 'mosque':
      return 'للمساجد والمصليات';
    case 'hotel':
    case 'restaurant':
      return 'للفنادق والمطاعم';
    case 'car':
      return 'للعناية بالسيارات';
    default:
      return 'للمنازل والشقق';
  }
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
  static String whatsapp = 'https://wa.me/966500000000';
  static const String email = 'info@rahtk.sa';
  static const String phone = '+966500000000';

  static String heroTitle = 'نظافة تريحك.. وصيانة تريح بالك';
  static const String heroDescription =
      'من منظفات مصنعة بجودة ثابتة إلى فريق تشغيل وصيانة يوصلك في وقتك. سعر المفرد للبيت وسعر الكرتون للمدارس والمنشآت، بفاتورة واحدة ومشرف مسؤول.';
  static const String factoryBadge = 'مصنع سعودي معتمد';

  static void applyBootstrap(Map<String, dynamic> json) {
    whatsapp = _text(json['whatsapp'], whatsapp);
    heroTitle = _text(json['heroTitle'], heroTitle);

    final Object? rawPackages = json['packages'];
    if (rawPackages is List<Object?>) {
      final List<SitePackage> next = <SitePackage>[];
      for (final Object? entry in rawPackages) {
        if (entry is! Map<String, dynamic>) {
          continue;
        }
        final String audience = _text(entry['audience'], 'home');
        final Object? count = entry['itemsCount'];
        next.add(
          SitePackage(
            name: _text(entry['nameAr'], 'باقة راحتك'),
            audience: _audienceLabel(audience),
            description: _text(entry['description']),
            price: _riyal(entry['price']),
            oldPrice: entry['comparePrice'] == null
                ? ''
                : _riyal(entry['comparePrice']),
            contents: count is num ? '$count منتجات' : 'باقة جاهزة',
            image: _localImage(entry['imageUrl']),
          ),
        );
      }
      if (next.isNotEmpty) {
        packages = next;
      }
    }

    final Object? rawProducts = json['products'];
    if (rawProducts is List<Object?>) {
      final List<SiteProduct> next = <SiteProduct>[];
      for (final Object? entry in rawProducts) {
        if (entry is! Map<String, dynamic>) {
          continue;
        }
        next.add(
          SiteProduct(
            name: _text(entry['nameAr'], 'منتج راحتك'),
            category: _text(entry['category']),
            price: _riyal(entry['price']),
            image: _localImage(entry['imageUrl']),
          ),
        );
      }
      if (next.isNotEmpty) {
        bestSellers = next;
      }
    }

    final Object? rawCategories = json['categories'];
    if (rawCategories is List<Object?>) {
      final List<SiteCategory> next = <SiteCategory>[];
      final List<String> names = <String>[];
      for (final Object? entry in rawCategories) {
        if (entry is! Map<String, dynamic>) {
          continue;
        }
        final String name = _text(entry['nameAr'], 'قسم راحتك');
        names.add(name);
        next.add(
          SiteCategory(
            name: name,
            tagline: _text(entry['tagline']),
            image: _localImage(entry['imageUrl']),
          ),
        );
      }
      if (next.isNotEmpty) {
        shopCategories = next;
        categories = names;
      }
    }

    final Object? rawFaqs = json['faqs'];
    if (rawFaqs is List<Object?>) {
      final List<FaqEntry> next = <FaqEntry>[];
      for (final Object? entry in rawFaqs) {
        if (entry is! Map<String, dynamic>) {
          continue;
        }
        next.add(
          FaqEntry(
            question: _text(entry['question']),
            answer: _text(entry['answer']),
          ),
        );
      }
      if (next.isNotEmpty) {
        faqs = next;
      }
    }

    final Object? rawJobs = json['jobs'];
    if (rawJobs is List<Object?>) {
      final List<JobEntry> next = <JobEntry>[];
      for (final Object? entry in rawJobs) {
        if (entry is! Map<String, dynamic>) {
          continue;
        }
        next.add(
          JobEntry(
            title: _text(entry['title']),
            department: _text(entry['department']),
            city: _text(entry['city']),
            type: _text(entry['type']),
            salary: _text(entry['salary']),
            description: _text(entry['description']),
            requirements: _text(entry['requirements']),
          ),
        );
      }
      if (next.isNotEmpty) {
        jobs = next;
      }
    }

    final Object? rawCourses = json['courses'];
    if (rawCourses is List<Object?>) {
      final List<CourseEntry> next = <CourseEntry>[];
      for (final Object? entry in rawCourses) {
        if (entry is! Map<String, dynamic>) {
          continue;
        }
        next.add(
          CourseEntry(
            title: _text(entry['title']),
            category: _text(entry['category']),
            duration: _text(entry['duration']),
            mode: _text(entry['mode']),
            seats: _text(entry['seats']),
            venue: _text(entry['venue']),
            price: _text(entry['price']),
            description: _text(entry['description']),
          ),
        );
      }
      if (next.isNotEmpty) {
        courses = next;
      }
    }

    final Object? rawReviews = json['reviews'];
    if (rawReviews is List<Object?>) {
      final List<SiteReview> next = <SiteReview>[];
      for (final Object? entry in rawReviews) {
        if (entry is! Map<String, dynamic>) {
          continue;
        }
        next.add(
          SiteReview(
            name: _text(entry['name']),
            role: _text(entry['role']),
            quote: _text(entry['quote']),
          ),
        );
      }
      if (next.isNotEmpty) {
        reviews = next;
      }
    }

    final Object? rawStats = json['stats'];
    if (rawStats is List<Object?>) {
      final List<SiteStat> next = <SiteStat>[];
      final List<String> labels = <String>[];
      for (final Object? entry in rawStats) {
        if (entry is! Map<String, dynamic>) {
          continue;
        }
        final String value = _text(entry['value']);
        final String label = _text(entry['label']);
        labels.add('$value $label');
        next.add(SiteStat(value: value, label: label));
      }
      if (next.isNotEmpty) {
        siteStats = next;
        stats = labels;
      }
    }
  }

  static List<SiteStat> siteStats = <SiteStat>[
    const SiteStat(value: '+١٢', label: 'سنة في التصنيع والتشغيل'),
    const SiteStat(value: '+٤٠٠', label: 'منشأة ومدرسة تخدمها راحتك'),
    const SiteStat(value: '٨', label: 'أقسام منتجات وشعبة جملة'),
    const SiteStat(value: '٧ أيام', label: 'ضمان استرجاع على كل طلب'),
  ];

  static List<SiteTrust> trustItems = <SiteTrust>[
    const SiteTrust(
      title: 'تصنيع مرخّص',
      text: 'منتجات مسجّلة في هيئة الغذاء والدواء',
    ),
    const SiteTrust(
      title: 'مواد آمنة',
      text: 'تركيبات مطابقة للمواصفات السعودية',
    ),
    const SiteTrust(
      title: 'رقابة على كل دفعة',
      text: 'فحص قبل التغليف وتتبّع لكل رقم تشغيلة',
    ),
  ];

  static List<SiteBrand> ecosystem = <SiteBrand>[
    const SiteBrand(name: 'راحتك', image: logo),
    const SiteBrand(
      name: 'أكاديمية راحتك',
      image: 'assets/brand/logo-academy.png',
    ),
    const SiteBrand(name: 'نظافة راحتك', image: 'assets/brand/logo-clean.png'),
    const SiteBrand(
      name: 'فاتورة راحتك',
      image: 'assets/brand/logo-fatoora.png',
    ),
    const SiteBrand(name: 'إنجاز راحتك', image: 'assets/brand/logo-injaza.png'),
    const SiteBrand(name: 'مزاد راحتك', image: 'assets/brand/logo-mzadr.png'),
    const SiteBrand(name: 'شحن راحتك', image: 'assets/brand/logo-shipping.png'),
    const SiteBrand(name: 'رؤية 2030', image: visionImage),
  ];

  static List<SiteReview> reviews = <SiteReview>[
    const SiteReview(
      name: 'مدرسة الرواد',
      role: 'مدرسة',
      quote:
          'التوريد منتظم والأسعار ثابتة، وخدمة النظافة وفّرت علينا متابعة يومية.',
    ),
    const SiteReview(
      name: 'أم عبدالله',
      role: 'عميلة',
      quote: 'الباقة الشهرية تكفيني وأطلب مرة واحدة، والريحة تدوم فعلاً.',
    ),
    const SiteReview(
      name: 'فندق النخيل',
      role: 'فندق',
      quote: 'منتجات الفنادق الصغيرة وصلت بجودة جيدة وسعر مناسب.',
    ),
  ];

  static List<SiteService> services = <SiteService>[
    const SiteService(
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
    const SiteService(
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
    const SiteService(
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

  static List<SitePackage> packages = <SitePackage>[
    const SitePackage(
      name: 'باقة بيت راحتك',
      audience: 'للمنازل والشقق',
      description:
          'تغطية شهر كامل لبيت من 4 إلى 5 أشخاص: صابون سائل وعبوة ثانية برائحة العود، مع صابون صلب ومعقمات شخصية، ومنظفات المطبخ والحمام والأرضيات وملمع الزجاج ومطهر أسطح.',
      price: '99 ر.س',
      oldPrice: '118 ر.س',
      contents: '١٠ منتجات',
      image: 'assets/brand/pkg-home.webp',
    ),
    const SitePackage(
      name: 'باقة مدرسة راحتك',
      audience: 'للمدارس والروضات',
      description:
          'نظافة المدرسة بالجملة: 4 كراتين صابون سائل و4 كراتين معقم أرضيات سعة 5 لتر، مع كرتون منظف حمامات — تكفي الاستخدام اليومي في الفصول والمرافق.',
      price: '449 ر.س',
      oldPrice: '520 ر.س',
      contents: '٩ كراتين',
      image: 'assets/brand/pkg-school.webp',
    ),
    const SitePackage(
      name: 'باقة مسجد راحتك',
      audience: 'للمساجد والمصليات',
      description:
          'احتياج المسجد الأسبوعي: صابون سائل ومعقم ومنظف أرضيات، معطر للملابس، ومنظف للحمامات ودورات المياه.',
      price: '199 ر.س',
      oldPrice: '240 ر.س',
      contents: '٦ منتجات',
      image: 'assets/brand/pkg-mosque.webp',
    ),
    const SitePackage(
      name: 'باقة فندق ومطعم راحتك',
      audience: 'للفنادق والمطاعم',
      description:
          'تجهيز الغرف والمطعم: 24 شامبو وبلسم و24 صابون صلب بمقاسات الضيوف، مع مزيل شحوم ومنظف مطابخ للقسم التشغيلي ومعقم للجو.',
      price: '349 ر.س',
      oldPrice: '410 ر.س',
      contents: '٢٩ منتجاً',
      image: 'assets/brand/pkg-hotel.webp',
    ),
    const SitePackage(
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

  static List<SiteProduct> bestSellers = <SiteProduct>[
    const SiteProduct(
      name: 'صابون سائل',
      category: 'العناية الشخصية',
      price: '12 ر.س',
      image: 'assets/brand/pkg-home.webp',
    ),
    const SiteProduct(
      name: 'شامبو وبلسم',
      category: 'العناية الشخصية',
      price: '15 ر.س',
      image: 'assets/brand/pkg-hotel.webp',
    ),
    const SiteProduct(
      name: 'مطهرات أسطح',
      category: 'المطهرات والمعقمات',
      price: '11 ر.س',
      image: 'assets/brand/pkg-mosque.webp',
    ),
    const SiteProduct(
      name: 'صابون غسيل',
      category: 'غسيل الملابس',
      price: '13 ر.س',
      image: 'assets/brand/pkg-home.webp',
    ),
    const SiteProduct(
      name: 'منظف أطباق',
      category: 'نظافة المنزل',
      price: '10 ر.س',
      image: 'assets/brand/pkg-home.webp',
    ),
    const SiteProduct(
      name: 'شامبو سيارات',
      category: 'العناية بالسيارات',
      price: '13 ر.س',
      image: 'assets/brand/pkg-car.webp',
    ),
    const SiteProduct(
      name: 'للمدارس',
      category: 'النظافة المؤسسية',
      price: '180 ر.س',
      image: 'assets/brand/pkg-school.webp',
    ),
    const SiteProduct(
      name: 'منظف مصانع',
      category: 'الصناعي والثقيل',
      price: '22 ر.س',
      image: 'assets/brand/factory-banner.webp',
    ),
  ];

  static List<SiteCategory> shopCategories = <SiteCategory>[
    const SiteCategory(
      name: 'العناية الشخصية',
      tagline: 'صابون وشامبو ومعقمات للاستخدام اليومي',
      image: 'assets/brand/pkg-home.webp',
    ),
    const SiteCategory(
      name: 'المطهرات والمعقمات',
      tagline: 'تعقيم معتمد للأسطح والأرضيات والهواء',
      image: 'assets/brand/pkg-mosque.webp',
    ),
    const SiteCategory(
      name: 'غسيل الملابس',
      tagline: 'غسيل ومنعم ومزيلات بقع بروائح ثابتة',
      image: 'assets/brand/pkg-home.webp',
    ),
    const SiteCategory(
      name: 'نظافة المنزل',
      tagline: 'منظفات كل ركن في البيت',
      image: 'assets/brand/pkg-home.webp',
    ),
    const SiteCategory(
      name: 'قاتل الحشرات',
      tagline: 'حلول آمنة وفعالة للحشرات الزاحفة والطائرة',
      image: 'assets/brand/pkg-home.webp',
    ),
    const SiteCategory(
      name: 'النظافة المؤسسية',
      tagline: 'أسعار جملة بالكرتون للمدارس والمستشفيات والفنادق',
      image: 'assets/brand/pkg-school.webp',
    ),
    const SiteCategory(
      name: 'العناية بالسيارات',
      tagline: 'شامبو وملمع ومنظف داخلية',
      image: 'assets/brand/pkg-car.webp',
    ),
    const SiteCategory(
      name: 'الصناعي والثقيل',
      tagline: 'منظفات مصانع ومزيلات شحوم للاستخدام الشاق',
      image: 'assets/brand/factory-banner.webp',
    ),
  ];

  static List<String> categories = <String>[
    'العناية الشخصية',
    'المطهرات والمعقمات',
    'غسيل الملابس',
    'نظافة المنزل',
    'قاتل الحشرات',
    'النظافة المؤسسية',
    'العناية بالسيارات',
    'الصناعي والثقيل',
  ];

  static List<String> stats = <String>[
    '+١٢ سنة في التصنيع والتشغيل',
    '+٤٠٠ منشأة ومدرسة تخدمها راحتك',
    '٨ أقسام منتجات وشعبة جملة',
    '٧ أيام ضمان استرجاع على كل طلب',
  ];

  static List<String> sectors = <String>[
    'مدارس',
    'مستشفيات',
    'مساجد',
    'فنادق',
    'مطاعم',
    'شركات',
    'منازل',
  ];

  static List<FaqEntry> faqs = <FaqEntry>[
    const FaqEntry(
      question: 'ما هي راحتك للتشغيل والصيانة؟',
      answer:
          'راحتك للتشغيل والصيانة هي الذراع التشغيلي لمنظومة راحتك. نقدم التشغيل والصيانة والنظافة للبيوت والمدارس والمساجد والمنشآت، بفريق جاهز، ومشرف مسؤول، وفاتورة واحدة واضحة.',
    ),
    const FaqEntry(
      question: 'ما هي الخدمات التي تقدمونها؟',
      answer:
          'تشغيل وصيانة عامة، نظافة المنزل، نظافة مؤسسية، تنظيف خزانات وسجاد، العناية بالسيارات، مكافحة الحشرات، وتوريد منتجات النظافة.',
    ),
    const FaqEntry(
      question: 'من تخدمون؟',
      answer:
          'نخدم البيوت، المدارس، المساجد، المنشآت، المكاتب، الاستراحات، والمتاجر.',
    ),
    const FaqEntry(
      question: 'هل تخدمون المدارس فقط أم البيوت أيضاً؟',
      answer:
          'نخدم الاثنين. عندنا خدمة مفرد للبيت، وخدمة جملة وعقود للمدارس والمنشآت.',
    ),
    const FaqEntry(
      question: 'ما هي منتجات متجر راحتك؟',
      answer:
          'العناية الشخصية، المطهرات والمعقمات، غسيل الملابس، نظافة المنزل، قاتل الحشرات، النظافة المؤسسية، العناية بالسيارات.',
    ),
    const FaqEntry(
      question: 'هل منتجاتكم من مصنعكم؟',
      answer:
          'نعم. منتجاتنا من مصنعنا بالرياض، بجودة ثابتة على كل كرتون، وبسعر المصنع.',
    ),
    const FaqEntry(
      question: 'ما الفرق بين سعر المفرد وسعر الجملة؟',
      answer:
          'سعر المفرد للبيت، وسعر الجملة للمدارس والمنشآت والكميات الكبيرة.',
    ),
    const FaqEntry(
      question: 'هل الأسعار تشمل ضريبة القيمة المضافة؟',
      answer: 'نعم. جميع الأسعار في المتجر تشمل ضريبة القيمة المضافة.',
    ),
    const FaqEntry(
      question: 'كيف أطلب من المتجر؟',
      answer:
          'ادخل على راحتك للتشغيل والصيانة، اختر المنتجات، أضفها للسلة، وأتمم الطلب.',
    ),
    const FaqEntry(
      question: 'كيف أطلب خدمة تشغيل وصيانة؟',
      answer: 'من الموقع اضغط: اطلب عرض سعر، أو تواصل معنا عبر واتساب.',
    ),
    const FaqEntry(
      question: 'هل يوجد توصيل؟',
      answer:
          'نعم. توصيل سريع داخل الرياض وخارجها، للبيت والمدارس والمنشآت والمساجد.',
    ),
    const FaqEntry(
      question: 'كم يستغرق التوصيل؟',
      answer:
          'داخل الرياض توصيل سريع، وخارج الرياض حسب المدينة وشركة الشحن. ونبلغك بوقت التوصيل قبل تأكيد الطلب.',
    ),
    const FaqEntry(
      question: 'ما هي طرق الدفع؟',
      answer: 'مدى، Visa، Mastercard، تحويل بنكي، الدفع عند الاستلام.',
    ),
    const FaqEntry(
      question: 'هل أستطيع الدفع عند الاستلام؟',
      answer: 'نعم. الدفع عند الاستلام متاح للطلبات داخل نطاق التغطية.',
    ),
    const FaqEntry(
      question: 'هل يوجد عقد تشغيل وصيانة شهري أو سنوي؟',
      answer:
          'نعم. نوفر عقود بعقد واحد، وفريق جاهز، ومتابعة مستمرة، تناسب المدارس والمنشآت والمساجد.',
    ),
    const FaqEntry(
      question: 'ماذا يشمل عقد التشغيل والصيانة؟',
      answer:
          'يشمل النظافة والتشغيل والصيانة الدورية، وفريق ثابت، ومشرف مسؤول، وفاتورة واحدة، وتقارير متابعة.',
    ),
    const FaqEntry(
      question: 'هل يوجد مشرف مسؤول عن الخدمة؟',
      answer:
          'نعم. كل خدمة لها مشرف مسؤول، يتابع الفريق ويتأكد من الجودة قبل التسليم.',
    ),
    const FaqEntry(
      question: 'هل الفريق مدرب؟',
      answer:
          'نعم. فريقنا مدرب ومؤهل عبر أكاديمية راحتك، بعلم ومنهج وأخلاق مهنة.',
    ),
    const FaqEntry(
      question: 'هل توفرون مواد وأدوات النظافة؟',
      answer:
          'نعم. نوفر المواد والأدوات من مصنعنا، أو نستخدم مواد العميل حسب الاتفاق في العقد.',
    ),
    const FaqEntry(
      question: 'هل تقدمون خدمة تنظيف الخزانات؟',
      answer: 'نعم. تنظيف وتعقيم الخزانات بمواد معتمدة وفريق متخصص.',
    ),
    const FaqEntry(
      question: 'هل تقدمون خدمة تنظيف السجاد؟',
      answer: 'نعم. تنظيف سجاد بمواد آمنة ومناسبة للمدارس والمساجد والبيوت.',
    ),
    const FaqEntry(
      question: 'هل تقدمون مكافحة الحشرات؟',
      answer: 'نعم. مكافحة حشرات آمنة للبيوت والمدارس والمنشآت، بمواد معتمدة.',
    ),
    const FaqEntry(
      question: 'هل تقدمون خدمة العناية بالسيارات؟',
      answer: 'نعم. منتجات وخدمات العناية بالسيارات، للغسيل والتنظيف والحماية.',
    ),
    const FaqEntry(
      question: 'هل يوجد ضمان على الخدمة؟',
      answer:
          'نعم. إذا كان هناك أي ملاحظة، نعيد المعالجة ونصححها، لأن وعدنا: راحتك أولاً.',
    ),
    const FaqEntry(
      question: 'هل أستطيع تعديل أو إلغاء طلبي؟',
      answer: 'نعم. تواصل معنا قبل تجهيز الطلب وشحنه، ونعدل أو نلغي لك الطلب.',
    ),
    const FaqEntry(
      question: 'هل أستطيع استرجاع المنتج؟',
      answer:
          'نعم، حسب سياسة الاسترجاع. إذا كان المنتج بحالته الأصلية ولم يُستخدم، تواصل معنا ونخدمك.',
    ),
    const FaqEntry(
      question: 'هل يوجد حد أدنى للطلب بالجملة؟',
      answer:
          'نعم. طلب الجملة يكون بالكرتون أو بالكميات المحددة في المتجر، ونعطيك سعر جملة خاص.',
    ),
    const FaqEntry(
      question: 'هل تتعاملون مع الجهات الحكومية والخاصة؟',
      answer:
          'نعم. نتعامل مع المدارس الحكومية والخاصة، والمساجد، والمنشآت الحكومية والخاصة، بعقود وفواتير رسمية.',
    ),
    const FaqEntry(
      question: 'كيف أتابع طلبي؟',
      answer:
          'من حسابك في الموقع، أو من الواتساب، ونرسل لك تحديثات الطلب والتوصيل.',
    ),
    const FaqEntry(
      question: 'كيف أتواصل معكم؟',
      answer:
          'الموقع: راحتك للتشغيل والصيانة. الواتساب متاح للتواصل الفوري، والبريد: info@rahtk.sa.',
    ),
  ];

  static List<JobEntry> jobs = <JobEntry>[
    const JobEntry(
      title: 'عامل نظافة للمنشآت',
      department: 'التشغيل',
      city: 'الرياض',
      type: 'دوام كامل',
      salary: 'حسب الخبرة',
      description:
          'الانضمام إلى فرق النظافة في المدارس والمنشآت، مع تدريب على خطة العمل ومواد التنظيف.',
      requirements: 'خبرة في النظافة أو الرغبة في التعلّم، والالتزام بالدوام.',
    ),
    const JobEntry(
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
    const JobEntry(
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

  static List<CourseEntry> courses = <CourseEntry>[
    const CourseEntry(
      title: 'أساسيات النظافة المهنية',
      category: 'فني',
      duration: '٦ ساعات',
      mode: 'حضوري',
      seats: '١٢ مقعد',
      venue: 'الرياض',
      price: 'مجانية',
      description: 'تعريف بالمواد والمعدات وخطوات التنظيف اليومي والعميق.',
    ),
    const CourseEntry(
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
    const CourseEntry(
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
