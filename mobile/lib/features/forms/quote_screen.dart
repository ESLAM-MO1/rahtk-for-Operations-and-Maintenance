import 'package:flutter/material.dart';

import '../../core/data/site_repository.dart';
import '../../core/design_system/components/app_badge.dart';
import '../../core/design_system/components/app_button.dart';
import '../../core/design_system/components/app_card.dart';
import '../../core/design_system/components/app_field.dart';
import '../../core/design_system/components/app_scaffold.dart';
import '../../core/design_system/tokens.dart';
import '../../core/models/catalog.dart';
import '../../core/network/site_api.dart';
import '../../core/utils/links.dart';
import '../services/service_content.dart';

final class QuoteScreen extends StatefulWidget {
  const QuoteScreen({super.key});

  @override
  State<QuoteScreen> createState() => _QuoteScreenState();
}

final class _QuoteScreenState extends State<QuoteScreen> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _note = TextEditingController();
  int _service = 0;
  bool _busy = false;
  String? _number;

  Future<void> _submit() async {
    if (_name.text.trim().length < 2 || _phone.text.trim().length < 9) {
      showAppMessage(context, 'اكتب الاسم ورقم الجوال', error: true);
      return;
    }
    setState(() => _busy = true);
    try {
      final String number = await SiteApi().submitQuote(
        name: _name.text.trim(),
        phone: _phone.text.trim(),
        service: servicePages[_service].title,
        note: _note.text.trim(),
      );
      if (!mounted) {
        return;
      }
      setState(() => _number = number);
      _name.clear();
      _phone.clear();
      _note.clear();
    } catch (error) {
      if (mounted) {
        showAppMessage(
          context,
          error.toString().split(':').last.trim(),
          error: true,
        );
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Scaffold(
      backgroundColor: palette.surface,
      appBar: AppBar(title: const Text('طلب عرض سعر')),
      body: FutureBuilder<Bootstrap>(
        future: SiteRepository.bootstrap(),
        builder: (BuildContext context, AsyncSnapshot<Bootstrap> snapshot) {
          final String whatsapp = snapshot.data?.whatsappNumber ?? '';
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.x4) + bottomInset(context),
            children: <Widget>[
              Text(
                'طلب عرض سعر',
                style: AppTypography.headline.copyWith(
                  fontWeight: FontWeight.w300,
                  color: palette.primary,
                ),
              ),
              const SizedBox(height: AppSpacing.x2),
              Text(
                'للطلبات المؤسسية والجملة: اكتب المنتجات والكميات التقريبية، وفريق المبيعات يجهز لك عرض سعر رسمي بفاتورة ضريبية.',
                style: AppTypography.body.copyWith(
                  color: palette.textSecondary,
                  height: 1.8,
                ),
              ),
              const SizedBox(height: AppSpacing.x4),
              if (_number != null) ...<Widget>[
                AppBand(
                  color: palette.successContainer,
                  child: Row(
                    children: <Widget>[
                      Icon(Icons.check_circle_outline, color: palette.success),
                      const SizedBox(width: AppSpacing.x2),
                      Expanded(
                        child: Text(
                          'تم إرسال طلبك برقم $_number. نراجعه ونتواصل معك خلال يوم عمل.',
                          style: AppTypography.caption.copyWith(
                            color: palette.onPrimaryContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.x4),
              ],
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'بيانات الطلب',
                      style: AppTypography.title.copyWith(
                        color: palette.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'كل حقل يساعدنا نجهز عرضك بدقة.',
                      style: AppTypography.caption.copyWith(
                        color: palette.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.x4),
                    AppTextField(
                      controller: _name,
                      label: 'الاسم / المنشأة',
                      hint: 'اسمك أو اسم الجهة',
                    ),
                    const SizedBox(height: AppSpacing.x3),
                    AppTextField(
                      controller: _phone,
                      label: 'الجوال',
                      hint: '05xxxxxxxx',
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: AppSpacing.x3),
                    Text(
                      'الخدمة',
                      style: AppTypography.label.copyWith(
                        color: palette.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.x2),
                    Wrap(
                      spacing: AppSpacing.x2,
                      runSpacing: AppSpacing.x2,
                      children: <Widget>[
                        for (
                          int index = 0;
                          index < servicePages.length;
                          index++
                        )
                          AppChip(
                            label: servicePages[index].title,
                            selected: index == _service,
                            onTap: () => setState(() => _service = index),
                          ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.x3),
                    AppTextField(
                      controller: _note,
                      label: 'المنتجات والكميات',
                      hint: 'مثال: 20 كرتون صابون سائل وسط + 10 كراتين مطهر',
                      maxLines: 5,
                    ),
                    const SizedBox(height: AppSpacing.x4),
                    AppButton(
                      label: 'إرسال طلب عرض السعر',
                      icon: Icons.send_outlined,
                      size: AppButtonSize.large,
                      expand: true,
                      busy: _busy,
                      busyLabel: 'جاري الإرسال...',
                      onPressed: _busy ? null : _submit,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.x4),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'كيف يمشي الطلب؟',
                      style: AppTypography.title.copyWith(
                        color: palette.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.x3),
                    const _Step(
                      icon: Icons.description_outlined,
                      text: 'ترسل المنتجات والكميات.',
                    ),
                    const _Step(
                      icon: Icons.timer_outlined,
                      text: 'نراجع التوفر ونجهز العرض خلال يوم عمل.',
                    ),
                    const _Step(
                      icon: Icons.phone_outlined,
                      text: 'نأكد التفاصيل والتوصيل معك.',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.x3),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'تفضل الاتصال المباشر؟',
                      style: AppTypography.title.copyWith(
                        color: palette.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.x1),
                    Text(
                      'فريق المبيعات من 9 صباحاً إلى 6 مساءً.',
                      style: AppTypography.caption.copyWith(
                        color: palette.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.x3),
                    AppButton(
                      label: 'واتساب المبيعات',
                      icon: Icons.chat_bubble_outline,
                      onPressed: whatsapp.isEmpty
                          ? null
                          : () => Links.whatsapp(whatsapp),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

final class _Step extends StatelessWidget {
  const _Step({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.x2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, size: 17, color: palette.primary),
          const SizedBox(width: AppSpacing.x2),
          Expanded(
            child: Text(
              text,
              style: AppTypography.caption.copyWith(
                color: palette.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
