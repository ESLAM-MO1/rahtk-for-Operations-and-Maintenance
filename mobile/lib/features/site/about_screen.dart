import 'package:flutter/material.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';

import '../../core/design_system/tokens.dart';
import '../../core/localization/strings.dart';
import '../../core/routing/app_router.dart';
import 'app_shell.dart';
import 'data.dart';

final class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SiteShell(
      tab: 3,
      title: Strings.about,
      child: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.x10),
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.all(AppSpacing.x4),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.sheet),
              child: Image.network(
                SiteData.factoryImage,
                height: 180,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  height: 180,
                  color: AppColors.primaryContainer,
                  child: const Icon(
                    Icons.factory_outlined,
                    color: AppColors.primary,
                    size: 56,
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text('من نحن', style: AppTypography.display),
                const SizedBox(height: AppSpacing.x2),
                const Text(Strings.homeBrief, style: AppTypography.bodyLarge),
                const SizedBox(height: AppSpacing.x3),
                const Text(
                  'راحتك للتشغيل والصيانة هي الذراع التشغيلي لمنظومة راحتك. من مصنعنا بالرياض نُصنع المنظفات، ومن فرقنا في الموقع نُشغّل ونصون المدارس والمنشآت والمساجد، بعقد واحد وفاتورة واحدة ومشرف مسؤول.',
                  style: AppTypography.body,
                ),
                const SizedBox(height: AppSpacing.x3),
                Text(
                  'منظومة واحدة | علامة واحدة | وعد واحد: راحتك',
                  style: AppTypography.label.copyWith(color: AppColors.primary),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.x6),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.x4),
            child: Text(Strings.whyUs, style: AppTypography.title),
          ),
          const SizedBox(height: AppSpacing.x3),
          for (final String item in SiteData.stats)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.x4,
                0,
                AppSpacing.x4,
                AppSpacing.x2,
              ),
              child: FCard(
                child: Row(
                  children: <Widget>[
                    const Icon(
                      Icons.check_circle_outline,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: AppSpacing.x3),
                    Expanded(child: Text(item, style: AppTypography.label)),
                  ],
                ),
              ),
            ),
          const SizedBox(height: AppSpacing.x4),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.x4),
            child: Text('من نخدم', style: AppTypography.title),
          ),
          const SizedBox(height: AppSpacing.x3),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x4),
            child: Wrap(
              spacing: AppSpacing.x2,
              runSpacing: AppSpacing.x2,
              children: <Widget>[
                for (final String sector in SiteData.sectors)
                  Chip(
                    label: Text(sector, style: AppTypography.label),
                    backgroundColor: AppColors.primaryContainer,
                  ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.x6),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x4),
            child: FButton(
              onPress: () => context.push(AppRoutes.quote),
              child: const Text(Strings.requestQuote),
            ),
          ),
        ],
      ),
    );
  }
}
