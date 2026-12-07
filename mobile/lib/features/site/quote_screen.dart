import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/design_system/tokens.dart';
import '../../core/localization/strings.dart';
import 'app_shell.dart';
import 'data.dart';

final class QuoteScreen extends StatefulWidget {
  const QuoteScreen({super.key});

  @override
  State<QuoteScreen> createState() => _QuoteScreenState();
}

final class _QuoteScreenState extends State<QuoteScreen> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController detailsController = TextEditingController();
  String selectedService = SiteData.services.first.title;

  @override
  void dispose() {
    nameController.dispose();
    phoneController.dispose();
    detailsController.dispose();
    super.dispose();
  }

  void submit() {
    final String text =
        'طلب عرض سعر\n'
        'الاسم: ${nameController.text.trim()}\n'
        'الجوال: ${phoneController.text.trim()}\n'
        'الخدمة: $selectedService\n'
        'التفاصيل: ${detailsController.text.trim()}';
    launchUrl(
      Uri.parse('${SiteData.whatsapp}?text=${Uri.encodeComponent(text)}'),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SiteShell(
      tab: 0,
      title: Strings.requestQuote,
      child: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.x10),
        children: <Widget>[
          Container(
            width: double.infinity,
            margin: const EdgeInsets.all(AppSpacing.x4),
            padding: const EdgeInsets.all(AppSpacing.x5),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(AppRadius.sheet),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'اطلب عرض سعر',
                  style: AppTypography.headline.copyWith(
                    color: AppColors.onPrimary,
                  ),
                ),
                const SizedBox(height: AppSpacing.x2),
                Text(
                  'أخبرنا بحجم العمل ونوع المنشأة، وسنعود إليك بعرض واضح وسعر مناسب خلال ساعات العمل.',
                  style: AppTypography.body.copyWith(
                    color: AppColors.onPrimary,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x4),
            child: FCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  TextField(
                    controller: nameController,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(labelText: 'الاسم'),
                  ),
                  const SizedBox(height: AppSpacing.x3),
                  TextField(
                    controller: phoneController,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(labelText: 'رقم الجوال'),
                  ),
                  const SizedBox(height: AppSpacing.x3),
                  DropdownButtonFormField<String>(
                    initialValue: selectedService,
                    decoration: const InputDecoration(labelText: 'الخدمة'),
                    items: <DropdownMenuItem<String>>[
                      for (final SiteService service in SiteData.services)
                        DropdownMenuItem<String>(
                          value: service.title,
                          child: Text(
                            service.title,
                            style: AppTypography.label,
                          ),
                        ),
                    ],
                    onChanged: (String? value) {
                      if (value != null) {
                        setState(() => selectedService = value);
                      }
                    },
                  ),
                  const SizedBox(height: AppSpacing.x3),
                  TextField(
                    controller: detailsController,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      labelText: 'تفاصيل الطلب',
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.x4),
                  FButton(
                    onPress: submit,
                    child: const Text('إرسال الطلب عبر واتساب'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.x6),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x4),
            child: FCard(
              child: const Column(
                children: <Widget>[
                  Text('كيف نبدأ؟', style: AppTypography.title),
                  SizedBox(height: AppSpacing.x2),
                  Text(
                    'نستقبل طلبك، نعاين الموقع، نرسل العرض، ثم نبدأ بعقد واضح وفريق محدد ومشرف مسؤول.',
                    textAlign: TextAlign.center,
                    style: AppTypography.body,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
