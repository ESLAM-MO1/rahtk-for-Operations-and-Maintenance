String _httpImage(Object? raw) {
  final String value = (raw ?? '').toString();
  return value.startsWith('http') ? value : '';
}

final class SiteCategory {
  const SiteCategory({
    required this.slug,
    required this.nameAr,
    required this.tagline,
    required this.imageUrl,
    required this.count,
  });

  factory SiteCategory.fromJson(Map<String, dynamic> json) => SiteCategory(
    slug: (json['slug'] ?? json['nameAr'] ?? '').toString(),
    nameAr: (json['nameAr'] ?? '').toString(),
    tagline: (json['tagline'] ?? '').toString(),
    imageUrl: _httpImage(json['imageUrl']),
    count: (json['count'] as num?)?.toInt() ?? 0,
  );

  final String slug;
  final String nameAr;
  final String tagline;
  final String imageUrl;
  final int count;
}

final class SiteVariant {
  const SiteVariant({
    required this.id,
    required this.size,
    required this.scent,
    required this.retailPrice,
    required this.wholesalePrice,
    required this.stock,
  });

  factory SiteVariant.fromJson(Map<String, dynamic> json) => SiteVariant(
    id: (json['id'] ?? '').toString(),
    size: (json['size'] ?? '').toString(),
    scent: json['scent']?.toString(),
    retailPrice: (json['retailPrice'] as num?)?.toInt() ?? 0,
    wholesalePrice: (json['wholesalePrice'] as num?)?.toInt(),
    stock: (json['stock'] as num?)?.toInt() ?? 0,
  );

  final String id;
  final String size;
  final String? scent;
  final int retailPrice;
  final int? wholesalePrice;
  final int stock;
}

final class SiteProduct {
  const SiteProduct({
    required this.slug,
    required this.nameAr,
    required this.description,
    required this.category,
    required this.categorySlug,
    required this.imageUrl,
    required this.variants,
  });

  factory SiteProduct.fromJson(Map<String, dynamic> json) => SiteProduct(
    slug: (json['slug'] ?? '').toString(),
    nameAr: (json['nameAr'] ?? '').toString(),
    description: (json['description'] ?? '').toString(),
    category: (json['category'] ?? '').toString(),
    categorySlug: (json['categorySlug'] ?? '').toString(),
    imageUrl: _httpImage(json['imageUrl']),
    variants: ((json['variants'] as List<Object?>?) ?? const <Object?>[])
        .whereType<Map<String, dynamic>>()
        .map(SiteVariant.fromJson)
        .toList(growable: false),
  );

  final String slug;
  final String nameAr;
  final String description;
  final String category;
  final String categorySlug;
  final String imageUrl;
  final List<SiteVariant> variants;

  int get cheapestPrice {
    int min = variants.isEmpty ? 0 : variants.first.retailPrice;
    for (final SiteVariant variant in variants) {
      if (variant.retailPrice < min) {
        min = variant.retailPrice;
      }
    }
    return min;
  }

  int? get wholesalePrice {
    for (final SiteVariant variant in variants) {
      if (variant.wholesalePrice != null) {
        return variant.wholesalePrice;
      }
    }
    return null;
  }

  String? get image => imageUrl.isEmpty ? null : imageUrl;
}

const Map<String, String> categoryIcons = <String, String>{
  'personal-care': '🧴',
  'disinfectants': '🧼',
  'laundry': '👕',
  'home-cleaning': '🏠',
  'insect-control': '🦟',
  'institutional': '🏢',
  'car-care': '🚗',
  'industrial': '⚙️',
};

String categoryIcon(String slug, {String fallback = '✨'}) =>
    categoryIcons[slug] ?? fallback;

final class SitePackage {
  const SitePackage({
    required this.slug,
    required this.nameAr,
    required this.audience,
    required this.description,
    required this.price,
    required this.comparePrice,
    required this.subscriptionPrice,
    required this.imageUrl,
    required this.itemsCount,
    required this.items,
  });

  factory SitePackage.fromJson(Map<String, dynamic> json) => SitePackage(
    slug: (json['slug'] ?? '').toString(),
    nameAr: (json['nameAr'] ?? '').toString(),
    audience: (json['audience'] ?? '').toString(),
    description: (json['description'] ?? '').toString(),
    price: (json['price'] as num?)?.toInt() ?? 0,
    comparePrice: (json['comparePrice'] as num?)?.toInt(),
    subscriptionPrice: (json['subscriptionPrice'] as num?)?.toInt(),
    imageUrl: (json['imageUrl'] ?? '').toString(),
    itemsCount: (json['itemsCount'] as num?)?.toInt() ?? 0,
    items: ((json['items'] as List<Object?>?) ?? const <Object?>[])
        .whereType<Map<String, dynamic>>()
        .map(SitePackageItem.fromJson)
        .toList(growable: false),
  );

  final String slug;
  final String nameAr;
  final String audience;
  final String description;
  final int price;
  final int? comparePrice;
  final int? subscriptionPrice;
  final String imageUrl;
  final int itemsCount;
  final List<SitePackageItem> items;

  String get audienceLabel => placeLabel(audience);
}

final class SitePackageItem {
  const SitePackageItem({
    required this.productName,
    required this.qty,
    required this.size,
    required this.scent,
  });

  factory SitePackageItem.fromJson(Map<String, dynamic> json) =>
      SitePackageItem(
        productName: (json['productName'] ?? '').toString(),
        qty: (json['qty'] as num?)?.toInt() ?? 0,
        size: json['size']?.toString(),
        scent: json['scent']?.toString(),
      );

  final String productName;
  final int qty;
  final String? size;
  final String? scent;

  String get variantLabel {
    final String sizeText = size == null ? '' : sizeLabel(size!);
    final String scentText = scent == null ? '' : scentLabel(scent);
    if (sizeText.isEmpty) {
      return scentText;
    }
    return scentText.isEmpty ? sizeText : '$sizeText / $scentText';
  }
}

final class SiteFaq {
  const SiteFaq({required this.question, required this.answer});
  factory SiteFaq.fromJson(Map<String, dynamic> json) => SiteFaq(
    question: (json['question'] ?? '').toString(),
    answer: (json['answer'] ?? '').toString(),
  );

  final String question;
  final String answer;
}

final class SiteJob {
  const SiteJob({
    required this.title,
    required this.department,
    required this.city,
    required this.type,
    required this.salary,
    required this.description,
    required this.requirements,
  });

  factory SiteJob.fromJson(Map<String, dynamic> json) => SiteJob(
    title: (json['title'] ?? '').toString(),
    department: (json['department'] ?? '').toString(),
    city: (json['city'] ?? '').toString(),
    type: (json['type'] ?? '').toString(),
    salary: (json['salary'] ?? '').toString(),
    description: (json['description'] ?? '').toString(),
    requirements: (json['requirements'] ?? '').toString(),
  );

  final String title;
  final String department;
  final String city;
  final String type;
  final String salary;
  final String description;
  final String requirements;
}

final class SiteCourse {
  const SiteCourse({
    required this.title,
    required this.category,
    required this.duration,
    required this.mode,
    required this.seats,
    required this.venue,
    required this.price,
    required this.description,
  });

  factory SiteCourse.fromJson(Map<String, dynamic> json) => SiteCourse(
    title: (json['title'] ?? '').toString(),
    category: (json['category'] ?? '').toString(),
    duration: (json['duration'] ?? '').toString(),
    mode: (json['mode'] ?? '').toString(),
    seats: (json['seats'] ?? '').toString(),
    venue: (json['venue'] ?? '').toString(),
    price: (json['price'] ?? '').toString(),
    description: (json['description'] ?? '').toString(),
  );

  final String title;
  final String category;
  final String duration;
  final String mode;
  final String seats;
  final String venue;
  final String price;
  final String description;
}

final class SiteReview {
  const SiteReview({
    required this.name,
    required this.role,
    required this.quote,
  });
  factory SiteReview.fromJson(Map<String, dynamic> json) => SiteReview(
    name: (json['name'] ?? '').toString(),
    role: (json['role'] ?? '').toString(),
    quote: (json['quote'] ?? '').toString(),
  );

  final String name;
  final String role;
  final String quote;
}

final class SiteStat {
  const SiteStat({required this.value, required this.label});
  factory SiteStat.fromJson(Map<String, dynamic> json) => SiteStat(
    value: (json['value'] ?? '').toString(),
    label: (json['label'] ?? '').toString(),
  );

  final String value;
  final String label;
}

final class SiteSection {
  const SiteSection({
    required this.key,
    required this.title,
    required this.items,
  });
  factory SiteSection.of(String key, Map<String, dynamic>? payload) =>
      SiteSection(
        key: key,
        title: (payload?['title'] ?? '').toString(),
        items: ((payload?['items'] as List<Object?>?) ?? const <Object?>[])
            .whereType<Map<String, dynamic>>()
            .toList(growable: false),
      );

  final String key;
  final String title;
  final List<Map<String, dynamic>> items;
}

final class SiteContact {
  const SiteContact({
    required this.whatsapp,
    required this.phone,
    required this.email,
    required this.address,
  });

  factory SiteContact.fromJson(Map<String, dynamic>? json) => SiteContact(
    whatsapp: (json?['whatsapp'] ?? '').toString(),
    phone: (json?['phone'] ?? '').toString(),
    email: (json?['email'] ?? '').toString(),
    address: (json?['address'] ?? '').toString(),
  );

  final String whatsapp;
  final String phone;
  final String email;
  final String address;
}

final class Bootstrap {
  const Bootstrap({
    required this.heroTitle,
    required this.whatsappUrl,
    required this.whatsappNumber,
    required this.contact,
    required this.categories,
    required this.products,
    required this.packages,
    required this.faqs,
    required this.jobs,
    required this.courses,
    required this.reviews,
    required this.stats,
    required this.sections,
  });
  factory Bootstrap.fromJson(Map<String, dynamic> json) {
    String whatsappUrl = (json['whatsapp'] ?? '').toString();
    if (whatsappUrl.startsWith('https://wa.me/')) {
      whatsappUrl = whatsappUrl.substring('https://wa.me/'.length);
    }
    return Bootstrap(
      heroTitle: (json['heroTitle'] ?? '').toString(),
      whatsappUrl: whatsappUrl,
      whatsappNumber: whatsappUrl,
      contact: SiteContact.fromJson(json['contact'] as Map<String, dynamic>?),
      categories: _list(json['categories'], SiteCategory.fromJson),
      products: _list(json['products'], SiteProduct.fromJson),
      packages: _list(json['packages'], SitePackage.fromJson),
      faqs: _list(json['faqs'], SiteFaq.fromJson),
      jobs: _list(json['jobs'], SiteJob.fromJson),
      courses: _list(json['courses'], SiteCourse.fromJson),
      reviews: _list(json['reviews'], SiteReview.fromJson),
      stats: _list(json['stats'], SiteStat.fromJson),
      sections:
          ((json['sections'] as Map<String, dynamic>?) ?? <String, dynamic>{})
              .map(
                (String key, Object? value) =>
                    MapEntry<String, Map<String, dynamic>>(
                      key,
                      value is Map<String, dynamic>
                          ? value
                          : <String, dynamic>{},
                    ),
              ),
    );
  }

  final String heroTitle;
  final String whatsappUrl;
  final String whatsappNumber;
  final SiteContact contact;
  final List<SiteCategory> categories;
  final List<SiteProduct> products;
  final List<SitePackage> packages;
  final List<SiteFaq> faqs;
  final List<SiteJob> jobs;
  final List<SiteCourse> courses;
  final List<SiteReview> reviews;
  final List<SiteStat> stats;
  final Map<String, Map<String, dynamic>> sections;

  static List<T> _list<T>(
    Object? raw,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    return ((raw as List<Object?>?) ?? const <Object?>[])
        .whereType<Map<String, dynamic>>()
        .map(fromJson)
        .toList(growable: false);
  }
}

const Map<String, String> sizeLabels = <String, String>{
  'small': 'صغير',
  'medium': 'وسط',
  'large': 'كبير',
  'carton': 'كرتون',
};

const Map<String, String> scentLabels = <String, String>{
  'oud': 'عود',
  'lavender': 'لافندر',
  'lemon': 'ليمون',
  'unscented': 'بدون رائحة',
};

const Map<String, String> placeLabels = <String, String>{
  'home': 'منزل',
  'school': 'مدرسة',
  'hospital': 'مستشفى',
  'mosque': 'مسجد',
  'hotel': 'فندق',
  'restaurant': 'مطعم',
  'office': 'شركة',
  'car': 'سيارة',
};

const Map<String, String> serviceLabels = <String, String>{
  'cleaning': 'عمال نظافة',
  'maintenance': 'صيانة عامة',
  'deep-cleaning': 'تنظيف عميق',
};

const Map<String, String> orderStatusLabels = <String, String>{
  'pending': 'بانتظار التأكيد',
  'confirmed': 'مؤكد',
  'shipped': 'قيد التوصيل',
  'delivered': 'تم التوصيل',
  'cancelled': 'ملغي',
};

const Map<String, String> quoteStatusLabels = <String, String>{
  'requested': 'جديد',
  'new': 'جديد',
  'in_review': 'قيد المراجعة',
  'sent': 'أُرسل للعميل',
  'accepted': 'مقبول',
  'rejected': 'مرفوض',
  'converted': 'تحول لعقد',
};

String sizeLabel(String size) => sizeLabels[size] ?? size;

String scentLabel(String? scent) => scent == null || scent.isEmpty
    ? 'بدون رائحة'
    : (scentLabels[scent] ?? scent);

String placeLabel(String audience) => placeLabels[audience] ?? audience;

String serviceLabel(String kind) => serviceLabels[kind] ?? kind;

String orderStatusLabel(String status) => orderStatusLabels[status] ?? status;

String quoteStatusLabel(String status) => quoteStatusLabels[status] ?? status;

String arabicCount(int value, String one, String two, String many) {
  if (value == 1) {
    return one;
  }
  if (value == 2) {
    return two;
  }
  return '$value $many';
}

String arabicCountProducts(int value) =>
    arabicCount(value, 'منتج واحد', 'منتجان', 'منتجات');
