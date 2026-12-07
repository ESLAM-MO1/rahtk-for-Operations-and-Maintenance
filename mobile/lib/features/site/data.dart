class SiteService {
  const SiteService({
    required this.title,
    required this.tagline,
    required this.intro,
    required this.icon,
    required this.bullets,
  });
  final String title;
  final String tagline;
  final String intro;
  final String icon;
  final List<String> bullets;
}

class SitePackage {
  const SitePackage({
    required this.name,
    required this.audience,
    required this.description,
    required this.price,
    required this.image,
  });
  final String name;
  final String audience;
  final String description;
  final String price;
  final String image;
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
  static const String baseUrl = 'https://rahatk.sa';
  static const String logo = '$baseUrl/brand/logo.png';
  static const String heroImage = '$baseUrl/brand/hero-delivery.webp';
  static const String servicesImage = '$baseUrl/brand/services-banner.webp';
  static const String factoryImage = '$baseUrl/brand/factory-illustration.webp';
  static const String profilePdf = '$baseUrl/rahtk-profile.pdf';
  static const String whatsapp = 'https://wa.me/966500000000';

  static const List<SiteService> services = [
    SiteService(
      title: 'عمال نظافة للمنشآت',
      tagline: 'فريق مقيم أو زيارات مجدولة',
      intro:
          'نوفر عمالة نظافة مدرّبة للمدارس والشركات والمساجد والفنادق، بعقود شهرية أو سنوية، مع مشرف مسؤول ومتابعة يومية.',
      icon: 'cleaning',
      bullets: [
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
      bullets: [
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
      bullets: [
        'تعقيم خزانات مع شهادة',
        'غسيل سجاد وكنب بالبخار',
        'تنظيف واجهات زجاج وكلادينج',
        'تصوير قبل وبعد',
      ],
    ),
  ];

  static const List<SitePackage> packages = [
    SitePackage(
      name: 'باقة البيت',
      audience: 'للمنازل والشقق',
      description: 'كل احتياجات النظافة اليومية للبيت في كرتون واحد بسعر أوفر.',
      price: '189 ر.س',
      image: '$baseUrl/brand/pkg-home.webp',
    ),
    SitePackage(
      name: 'باقة المدرسة',
      audience: 'للمدارس والروضات',
      description: 'منظفات ومطهرات بكميات تناسب الفصول والمعامل والحمامات.',
      price: '649 ر.س',
      image: '$baseUrl/brand/pkg-school.webp',
    ),
    SitePackage(
      name: 'باقة المسجد',
      audience: 'للمساجد والمصليات',
      description: 'عناية كاملة بالسجاد والمطهرات والروائح بكميات مناسبة.',
      price: '579 ر.س',
      image: '$baseUrl/brand/pkg-mosque.webp',
    ),
    SitePackage(
      name: 'باقة الفندق',
      audience: 'للفنادق والشقق الفندقية',
      description: 'توريد منتظم للغرف والحمامات والمناطق المشتركة.',
      price: '899 ر.س',
      image: '$baseUrl/brand/pkg-hotel.webp',
    ),
    SitePackage(
      name: 'باقة السيارة',
      audience: 'للعناية بالسيارات',
      description: 'غسيل وتلميع وحماية بمواد آمنة على الطلاء والمقصورة.',
      price: '229 ر.س',
      image: '$baseUrl/brand/pkg-car.webp',
    ),
  ];

  static const List<String> categories = [
    'العناية الشخصية',
    'المطهرات والمعقمات',
    'غسيل الملابس',
    'نظافة المنزل',
    'قاتل الحشرات',
    'النظافة المؤسسية',
    'العناية بالسيارات',
    'الصناعي والثقيل',
  ];

  static const List<String> stats = [
    '+١٢ سنة في التصنيع والتشغيل',
    '+٤٠٠ منشأة ومدرسة تخدمها راحتك',
    '٨ أقسام منتجات وشعبة جملة',
    '٧ أيام ضمان استرجاع على كل طلب',
  ];

  static const List<String> sectors = [
    'مدارس',
    'مستشفيات',
    'مساجد',
    'فنادق',
    'مطاعم',
    'شركات',
    'منازل',
  ];

  static const List<FaqEntry> faqs = [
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

  static const List<JobEntry> jobs = [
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

  static const List<CourseEntry> courses = [
    CourseEntry(
      title: 'أساسيات النظافة المهنية',
      category: 'فني',
      duration: '٦ ساعات',
      mode: 'حضوري',
      seats: '١٢ مقعد',
      venue: 'الرياض',
      price: 'مجانية',
      description: 'تعريف بالمaterials والمعدات وخطوات التنظيف اليومي والعميق.',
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
