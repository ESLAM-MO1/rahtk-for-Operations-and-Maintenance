import 'package:flutter/material.dart';
import 'package:getwidget/getwidget.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/design_system/tokens.dart';
import '../../core/localization/strings.dart';
import '../../core/network/site_api.dart';
import 'app_shell.dart';
import 'data.dart';
import 'ui.dart';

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

  Future<void> submit() async {
    final String name = nameController.text.trim();
    final String phone = phoneController.text.trim();
    final String details = detailsController.text.trim();
    final String text =
        'طلب عرض سعر\n'
        'الاسم: $name\n'
        'الجوال: $phone\n'
        'الخدمة: $selectedService\n'
        'التفاصيل: $details';

    final String? number = await SiteApi().submitQuote(
      name: name,
      phone: phone,
      service: selectedService,
      note: details,
    );

    if (!mounted) {
      return;
    }
    if (number != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('تم إرسال الطلب $number إلى إدارة راحتك')),
      );
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تعذر الإرسال للخادم، سيتم فتح واتساب')),
    );
    await launchUrl(
      Uri.parse('${SiteData.whatsapp}?text=${Uri.encodeComponent(text)}'),
    );
  }

  InputDecoration decoration(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: AppColors.surfaceSunken,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.x4,
        vertical: AppSpacing.x3,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.control),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.control),
        borderSide: const BorderSide(color: AppColors.border),
      ),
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
          const SizedBox(height: AppSpacing.x4),
          rahtkCard(
            color: AppColors.primary,
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const GFTypography(
                  text: 'اطلب عرض سعر',
                  type: GFTypographyType.typo3,
                  showDivider: false,
                  textColor: AppColors.onPrimary,
                  fontWeight: FontWeight.w700,
                ),
                const SizedBox(height: AppSpacing.x2),
                Text(
                  'أخبرنا بحجم العمل ونوع المنشأة، وسنعود إليك بعرض واضح وسعر مناسب خلال ساعات العمل.',
                  style: TextStyle(
                    color: AppColors.onPrimary.withValues(alpha: 0.9),
                    fontSize: 13,
                    height: 1.7,
                  ),
                ),
              ],
            ),
          ),
          rahtkCard(
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                GFTextField(
                  controller: nameController,
                  textDirection: TextDirection.rtl,
                  decoration: decoration('الاسم'),
                ),
                const SizedBox(height: AppSpacing.x3),
                GFTextField(
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  textDirection: TextDirection.rtl,
                  decoration: decoration('رقم الجوال'),
                ),
                const SizedBox(height: AppSpacing.x3),
                DropdownButtonFormField<String>(
                  initialValue: selectedService,
                  decoration: decoration('الخدمة'),
                  items: <DropdownMenuItem<String>>[
                    for (final SiteService service in SiteData.services)
                      DropdownMenuItem<String>(
                        value: service.title,
                        child: Text(service.title),
                      ),
                  ],
                  onChanged: (String? value) {
                    if (value != null) {
                      setState(() => selectedService = value);
                    }
                  },
                ),
                const SizedBox(height: AppSpacing.x3),
                GFTextField(
                  controller: detailsController,
                  maxLines: 4,
                  textDirection: TextDirection.rtl,
                  decoration: decoration('تفاصيل الطلب'),
                ),
              ],
            ),
            actions: <Widget>[
              rahtkButton(
                'إرسال الطلب',
                icon: Icons.send_outlined,
                onPressed: submit,
              ),
            ],
          ),
          rahtkCard(
            content: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'كيف نبدأ؟',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: AppSpacing.x2),
                Text(
                  'نستقبل طلبك، نعاين الموقع، نرسل العرض، ثم نبدأ بعقد واضح وفريق محدد ومشرف مسؤول.',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    height: 1.7,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
