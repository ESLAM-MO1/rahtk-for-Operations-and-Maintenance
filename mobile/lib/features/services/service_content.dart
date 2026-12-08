import 'package:flutter/material.dart';

final class ServiceContent {
  const ServiceContent({
    required this.slug,
    required this.title,
    required this.tagline,
    required this.intro,
    required this.icon,
    required this.bullets,
    required this.sectors,
  });

  final String slug;
  final String title;
  final String tagline;
  final String intro;
  final IconData icon;
  final List<String> bullets;
  final List<String> sectors;
}

const List<ServiceContent> servicePages = <ServiceContent>[
  ServiceContent(
    slug: 'cleaning',
    title: 'عمال نظافة للمنشآت',
    tagline: 'فريق مقيم أو زيارات مجدولة',
    intro:
        'نوفر عمالة نظافة مدرّبة للمدارس والشركات والمساجد والفنادق، بعقود شهرية أو سنوية، مع مشرف مسؤول ومتابعة يومية.',
    icon: Icons.cleaning_services_outlined,
    bullets: <String>[
      'عمالة نظامية مؤمّن عليها',
      'مشرف متابعة وخطة تنظيف مكتوبة',
      'مواد تنظيف من مصنعنا',
      'بديل فوري عند الغياب',
    ],
    sectors: <String>['مدارس', 'شركات', 'مساجد', 'فنادق', 'مستشفيات'],
  ),
  ServiceContent(
    slug: 'maintenance',
    title: 'صيانة عامة',
    tagline: 'سباكة وكهرباء وتكييف',
    intro:
        'فريق صيانة يغطي الأعطال اليومية والوقائية: سباكة، كهرباء، تكييف، وأعمال دهان بسيطة، بزيارات حسب العقد.',
    icon: Icons.build_outlined,
    bullets: <String>[
      'فنيون معتمدون',
      'استجابة خلال 24 ساعة',
      'قطع غيار أصلية',
      'تقرير لكل زيارة',
    ],
    sectors: <String>['مدارس', 'مستشفيات', 'فنادق', 'شركات', 'منازل'],
  ),
  ServiceContent(
    slug: 'deep-cleaning',
    title: 'تنظيف عميق',
    tagline: 'خزانات، سجاد، وواجهات',
    intro:
        'تنظيف وتعقيم شامل للخزانات والسجاد والكنب والواجهات الزجاجية، بمواد معتمدة وفريق متخصص.',
    icon: Icons.auto_awesome_outlined,
    bullets: <String>[
      'تعقيم خزانات مع شهادة',
      'غسيل سجاد وكنب بالبخار',
      'تنظيف واجهات زجاج وكلادينج',
      'تصوير قبل وبعد',
    ],
    sectors: <String>['مدارس', 'مساجد', 'فنادق', 'شركات', 'منازل'],
  ),
];

ServiceContent? findService(String slug) {
  for (final ServiceContent item in servicePages) {
    if (item.slug == slug) {
      return item;
    }
  }
  return null;
}
