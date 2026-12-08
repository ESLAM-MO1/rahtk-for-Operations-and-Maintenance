import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rahtk_mobile/core/design_system/tokens.dart';
import 'package:rahtk_mobile/features/site/ui.dart';

void main() {
  test('light and dark themes enable material 3', () {
    expect(AppTheme.light().useMaterial3, isTrue);
    expect(AppTheme.dark().useMaterial3, isTrue);
  });

  test('typography never drops below the readable minimum', () {
    final sizes = <double?>[
      AppTypography.display.fontSize,
      AppTypography.headline.fontSize,
      AppTypography.titleLarge.fontSize,
      AppTypography.title.fontSize,
      AppTypography.bodyLarge.fontSize,
      AppTypography.body.fontSize,
      AppTypography.label.fontSize,
      AppTypography.caption.fontSize,
    ];

    for (final size in sizes) {
      expect(size, isNotNull);
      expect(size!, greaterThanOrEqualTo(12));
    }
  });

  test('spacing tokens sit on the four point grid', () {
    for (final value in <double>[
      AppSpacing.x1,
      AppSpacing.x2,
      AppSpacing.x3,
      AppSpacing.x4,
      AppSpacing.x5,
      AppSpacing.x6,
      AppSpacing.x8,
      AppSpacing.x10,
      AppSpacing.x12,
      AppSpacing.x16,
    ]) {
      expect(value % 4, 0);
    }
  });

  test('touch target meets the accessibility minimum', () {
    expect(AppSize.touchTarget, greaterThanOrEqualTo(44));
  });

  test('primary button height is reachable', () {
    expect(AppSize.buttonHeight, greaterThanOrEqualTo(AppSize.touchTarget));
  });

  test('brand primary matches the website palette', () {
    expect(AppColors.primary, const Color(0xFF1B5E3E));
    expect(AppColors.primaryDeep, const Color(0xFF09372C));
    expect(AppColors.gold, const Color(0xFFC4A96B));
  });

  testWidgets('brand button renders its label', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(body: Center(child: rahtkButton('طلب عرض سعر'))),
      ),
    );

    expect(find.text('طلب عرض سعر'), findsOneWidget);
  });
}
