import 'package:flutter/material.dart';
import 'package:forui/forui.dart';

import '../../core/design_system/tokens.dart';
import '../../core/localization/strings.dart';
import 'app_shell.dart';
import 'data.dart';

final class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

final class _ShopScreenState extends State<ShopScreen> {
  final TextEditingController _search = TextEditingController();

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final List<String> categories = SiteData.categories
        .where((String item) => item.contains(_search.text.trim()))
        .toList();

    return SiteShell(
      tab: 2,
      title: Strings.store,
      child: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.x10),
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.all(AppSpacing.x4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text('متجر راحتك', style: AppTypography.headline),
                const SizedBox(height: AppSpacing.x2),
                const Text(
                  'منتجات مصنعنا مباشرة إليك بأسعار المصنع. اختر من أقسام النظافة الثمانية، وأضف الكرتون لطلب الجملة.',
                  style: AppTypography.body,
                ),
                const SizedBox(height: AppSpacing.x4),
                TextField(
                  controller: _search,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: 'ابحث عن منتج...',
                    prefixIcon: const Icon(
                      Icons.search,
                      color: AppColors.primary,
                    ),
                    filled: true,
                    fillColor: AppColors.surfaceRaised,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.control),
                      borderSide: const BorderSide(color: AppColors.border),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x4),
            child: Text(
              '${categories.length} قسم متاح — الأسعار تشمل ضريبة القيمة المضافة',
              style: AppTypography.caption,
            ),
          ),
          const SizedBox(height: AppSpacing.x3),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x4),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisExtent: 132,
              crossAxisSpacing: AppSpacing.x3,
              mainAxisSpacing: AppSpacing.x3,
            ),
            itemCount: categories.length,
            itemBuilder: (BuildContext context, int index) {
              return FCard(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    const CircleAvatar(
                      radius: 26,
                      backgroundColor: AppColors.primaryContainer,
                      child: Icon(
                        Icons.cleaning_services_outlined,
                        color: AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.x3),
                    Text(
                      categories[index],
                      textAlign: TextAlign.center,
                      style: AppTypography.label,
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
