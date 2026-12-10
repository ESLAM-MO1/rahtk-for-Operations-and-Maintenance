import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/data/site_repository.dart';
import '../../core/design_system/components/app_badge.dart';
import '../../core/design_system/components/app_button.dart';
import '../../core/design_system/components/app_card.dart';
import '../../core/design_system/components/app_field.dart';
import '../../core/design_system/components/app_scaffold.dart';
import '../../core/design_system/components/brand_image.dart';
import '../../core/design_system/components/price.dart';
import '../../core/design_system/components/state_message.dart';
import '../../core/design_system/tokens.dart';
import '../../core/models/catalog.dart';
import '../../core/money/money.dart';
import '../../core/network/site_api.dart';
import '../../core/routing/app_routes.dart';
import '../../core/utils/links.dart';

final class PackageScreen extends StatefulWidget {
  const PackageScreen({required this.slug, super.key});

  final String slug;

  @override
  State<PackageScreen> createState() => _PackageScreenState();
}

final class _PackageScreenState extends State<PackageScreen> {
  late Future<(SitePackage?, Bootstrap)> _future = _load();
  final TextEditingController _name = TextEditingController();
  final TextEditingController _phone = TextEditingController();
  final TextEditingController _address = TextEditingController();
  final TextEditingController _note = TextEditingController();
  bool _busy = false;

  Future<(SitePackage?, Bootstrap)> _load() async {
    final Bootstrap bootstrap = await SiteRepository.bootstrap();
    SitePackage? found;
    for (final SitePackage item in bootstrap.packages) {
      if (item.slug == widget.slug) {
        found = item;
      }
    }
    return (found, bootstrap);
  }

  Future<void> _submit(SitePackage item) async {
    if (_name.text.trim().isEmpty || _phone.text.trim().isEmpty) {
      showAppMessage(context, 'اكتب الاسم ورقم الجوال', error: true);
      return;
    }
    setState(() => _busy = true);
    try {
      await SiteApi().sendLead(
        name: _name.text.trim(),
        phone: _phone.text.trim(),
        source: 'package:${item.slug}',
        message:
            'طلب باقة ${item.nameAr} بسعر ${Money.sar(item.price)}'
            '${_address.text.trim().isEmpty ? '' : ' | العنوان: ${_address.text.trim()}'}'
            '${_note.text.trim().isEmpty ? '' : ' | ملاحظة: ${_note.text.trim()}'}',
      );
      if (!mounted) {
        return;
      }
      showAppMessage(context, 'وصلنا طلبك، بنتواصل معك لتأكيد التوصيل');
      _name.clear();
      _phone.clear();
      _address.clear();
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
    _address.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Scaffold(
      backgroundColor: palette.surface,
      appBar: AppBar(
        centerTitle: true,
        title: const Text('تفاصيل الباقة'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: palette.border),
        ),
      ),
      body: FutureBuilder<(SitePackage?, Bootstrap)>(
        future: _future,
        builder: (BuildContext context, AsyncSnapshot<(SitePackage?, Bootstrap)> snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const LoadingView();
          }
          if (snapshot.hasError) {
            return StateMessage(
              icon: Icons.cloud_off_outlined,
              title: 'تعذر تحميل الباقة',
              body: 'تحقق من الاتصال ثم أعد المحاولة.',
              actionLabel: 'إعادة المحاولة',
              onAction: () => setState(() => _future = _load()),
            );
          }
          final (SitePackage? item, Bootstrap bootstrap) = snapshot.data!;
          if (item == null) {
            return const StateMessage(
              icon: Icons.inventory_2_outlined,
              title: 'الباقة غير موجودة',
              body: 'تصفح بقية الباقات من صفحة الباقات.',
            );
          }

          return ListView(
            padding:
                const EdgeInsets.only(bottom: AppSpacing.x6) +
                bottomInset(context),
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.x4,
                  AppSpacing.x4,
                  AppSpacing.x4,
                  0,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.sheet),
                  child: AspectRatio(
                    aspectRatio: 4 / 3,
                    child: ColoredBox(
                      color: palette.surfaceRaised,
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.x3),
                        child: BrandImage(item.imageUrl, fit: BoxFit.contain),
                      ),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.x4,
                  AppSpacing.x5,
                  AppSpacing.x4,
                  0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    if (item.audienceLabel.isNotEmpty) ...<Widget>[
                      AppBadge(
                        item.audienceLabel,
                        color: palette.primaryContainer,
                        textColor: palette.onPrimaryContainer,
                      ),
                      const SizedBox(height: AppSpacing.x2),
                    ],
                    Text(
                      item.nameAr,
                      style: AppTypography.headline.copyWith(
                        color: palette.textPrimary,
                      ),
                    ),
                    if (item.description.isNotEmpty) ...<Widget>[
                      const SizedBox(height: AppSpacing.x2),
                      Text(
                        item.description,
                        style: AppTypography.body.copyWith(
                          color: palette.textSecondary,
                          height: 1.8,
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.x4),
                    PriceView(
                      halalas: item.price,
                      compareHalalas: item.comparePrice,
                      size: PriceSize.large,
                    ),
                    if (item.subscriptionPrice != null) ...<Widget>[
                      const SizedBox(height: AppSpacing.x2),
                      Row(
                        children: <Widget>[
                          Icon(
                            Icons.autorenew,
                            size: AppSize.iconSmall,
                            color: palette.primary,
                          ),
                          const SizedBox(width: AppSpacing.x1),
                          Text(
                            'اشتراك شهري: ${Money.sar(item.subscriptionPrice!)}',
                            style: AppTypography.caption.copyWith(
                              color: palette.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: AppSpacing.x4),
                    AppButton(
                      label: 'اطلب الباقة واتساب',
                      icon: Icons.chat_bubble_outline,
                      expand: true,
                      size: AppButtonSize.large,
                      onPressed: () => Links.whatsapp(
                        bootstrap.whatsappNumber,
                        text:
                            'مرحباً، أرغب بطلب ${item.nameAr} بسعر ${Money.sar(item.price)}.',
                      ),
                    ),
                  ],
                ),
              ),
              AppCard(
                margin: const EdgeInsets.fromLTRB(
                  AppSpacing.x4,
                  AppSpacing.x5,
                  AppSpacing.x4,
                  0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: palette.primaryContainer,
                            borderRadius: BorderRadius.circular(
                              AppRadius.control,
                            ),
                          ),
                          child: Icon(
                            Icons.inventory_2_outlined,
                            size: 18,
                            color: palette.onPrimaryContainer,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.x2),
                        Expanded(
                          child: Text(
                            'محتويات الباقة',
                            style: AppTypography.title.copyWith(
                              color: palette.textPrimary,
                            ),
                          ),
                        ),
                        Text(
                          arabicCountProducts(item.itemsCount),
                          style: AppTypography.micro.copyWith(
                            color: palette.textSecondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.x2),
                    for (final SitePackageItem row in item.items)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.x2,
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Padding(
                              padding: const EdgeInsets.only(top: 7),
                              child: Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: palette.primary,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.x2),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    row.productName,
                                    style: AppTypography.body.copyWith(
                                      color: palette.textPrimary,
                                    ),
                                  ),
                                  if (row.variantLabel.isNotEmpty)
                                    Text(
                                      row.variantLabel,
                                      style: AppTypography.micro.copyWith(
                                        color: palette.textSecondary,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSpacing.x2,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: palette.surfaceSunken,
                                borderRadius: BorderRadius.circular(
                                  AppRadius.pill,
                                ),
                              ),
                              child: Text(
                                '× ${row.qty}',
                                style: AppTypography.micro.copyWith(
                                  color: palette.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
              AppCard(
                margin: const EdgeInsets.fromLTRB(
                  AppSpacing.x4,
                  AppSpacing.x4,
                  AppSpacing.x4,
                  0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: palette.primaryContainer,
                            borderRadius: BorderRadius.circular(
                              AppRadius.control,
                            ),
                          ),
                          child: Icon(
                            Icons.edit_outlined,
                            size: 18,
                            color: palette.onPrimaryContainer,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.x2),
                        Text(
                          'اطلب الباقة',
                          style: AppTypography.titleLarge.copyWith(
                            fontSize: 18,
                            color: palette.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.x1),
                    Text(
                      'اكتب بياناتك ونتواصل معك لتأكيد العنوان والموعد.',
                      style: AppTypography.caption.copyWith(
                        color: palette.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.x4),
                    AppTextField(
                      controller: _name,
                      label: 'الاسم',
                      hint: 'اسمك الكامل',
                    ),
                    const SizedBox(height: AppSpacing.x3),
                    AppTextField(
                      controller: _phone,
                      label: 'الجوال',
                      hint: '05xxxxxxxx',
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: AppSpacing.x3),
                    AppTextField(
                      controller: _address,
                      label: 'العنوان',
                      hint: 'الحي، الشارع، أقرب معلم',
                    ),
                    const SizedBox(height: AppSpacing.x3),
                    AppTextField(
                      controller: _note,
                      label: 'ملاحظة',
                      hint: 'أي تفاصيل إضافية (اختياري)',
                      maxLines: 3,
                    ),
                    const SizedBox(height: AppSpacing.x4),
                    AppButton(
                      label: 'إرسال الطلب',
                      expand: true,
                      busy: _busy,
                      onPressed: _busy ? null : () => _submit(item),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.x4,
                  AppSpacing.x4,
                  AppSpacing.x4,
                  0,
                ),
                child: AppButton(
                  label: 'عرض سعر مؤسسي',
                  variant: AppButtonVariant.outline,
                  expand: true,
                  onPressed: () => context.push(AppRoutes.quote),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.x4,
                  AppSpacing.x4,
                  AppSpacing.x4,
                  AppSpacing.x2,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Icon(
                      Icons.local_shipping_outlined,
                      size: AppSize.iconSmall,
                      color: palette.primary,
                    ),
                    const SizedBox(width: AppSpacing.x2),
                    Expanded(
                      child: Text(
                        'توصيل مجاني فوق 300 ر.س • إمكانية الاشتراك الشهري بسعر أوفر • فاتورة ضريبية معتمدة',
                        style: AppTypography.micro.copyWith(
                          color: palette.textSecondary,
                        ),
                      ),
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
