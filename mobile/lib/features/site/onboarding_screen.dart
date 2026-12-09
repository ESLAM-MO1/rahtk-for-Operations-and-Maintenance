import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/design_system/components/app_button.dart';
import '../../core/design_system/tokens.dart';
import '../../core/routing/app_routes.dart';

final class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Scaffold(
      backgroundColor: palette.surfaceSunken,
      body: Column(
        children: <Widget>[
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: <Color>[palette.primaryDeep, palette.primary],
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.x6),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Image.asset(
                        'assets/brand/logo.png',
                        width: 140,
                        height: 140,
                        fit: BoxFit.contain,
                      ),
                      const SizedBox(height: AppSpacing.x6),
                      Text(
                        'نظافة تريحك.. وصيانة تريح بالك',
                        textAlign: TextAlign.center,
                        style: AppTypography.display.copyWith(
                          color: palette.onPrimary,
                          fontSize: 28,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.x3),
                      Text(
                        'منتجات من مصنعنا بالرياض وخدمات تشغيل وصيانة بعقد واحد، مع توصيل سريع وفاتورة واحدة.',
                        textAlign: TextAlign.center,
                        style: AppTypography.body.copyWith(
                          color: palette.onPrimary.withValues(alpha: 0.8),
                          height: 1.7,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.x6),
            decoration: BoxDecoration(
              color: palette.surfaceRaised,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(AppRadius.sheet * 1.5),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Container(
                        width: 18,
                        height: 5,
                        decoration: BoxDecoration(
                          color: palette.primary,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                      for (int i = 0; i < 2; i++)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(start: 4),
                          child: Container(
                            width: 5,
                            height: 5,
                            decoration: BoxDecoration(
                              color: palette.border,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.x5),
                  AppButton(
                    label: 'ابدأ الآن',
                    expand: true,
                    size: AppButtonSize.large,
                    onPressed: () => context.go(AppRoutes.home),
                  ),
                  TextButton(
                    onPressed: () => context.go(AppRoutes.home),
                    child: Text(
                      'تخطي',
                      style: AppTypography.caption.copyWith(
                        color: palette.textSecondary,
                      ),
                    ),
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
