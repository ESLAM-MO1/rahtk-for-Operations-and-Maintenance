import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/data/site_repository.dart';
import '../../core/design_system/components/app_button.dart';
import '../../core/design_system/components/app_card.dart';
import '../../core/design_system/components/app_scaffold.dart';
import '../../core/design_system/components/state_message.dart';
import '../../core/design_system/tokens.dart';
import '../../core/models/catalog.dart';
import '../../core/routing/app_routes.dart';
import '../../core/utils/links.dart';

final class FaqScreen extends StatefulWidget {
  const FaqScreen({super.key});

  @override
  State<FaqScreen> createState() => _FaqScreenState();
}

final class _FaqScreenState extends State<FaqScreen> {
  late Future<Bootstrap> _future = SiteRepository.bootstrap();
  final Set<int> _open = <int>{};

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return Scaffold(
      backgroundColor: palette.surface,
      appBar: AppBar(
        centerTitle: true,
        leadingWidth: 56,
        leading: Padding(
          padding: const EdgeInsetsDirectional.only(start: AppSpacing.x4),
          child: Center(
            child: Material(
              color: palette.surfaceRaised,
              clipBehavior: Clip.antiAlias,
              shape: CircleBorder(side: BorderSide(color: palette.border)),
              child: InkWell(
                onTap: () => Navigator.of(context).maybePop(),
                child: SizedBox(
                  width: 40,
                  height: 40,
                  child: Icon(
                    Icons.arrow_back,
                    size: AppSize.iconMedium,
                    color: palette.textPrimary,
                  ),
                ),
              ),
            ),
          ),
        ),
        actions: const <Widget>[SizedBox(width: 56)],
        title: Text(
          'الأسئلة الشائعة',
          style: AppTypography.titleLarge.copyWith(
            fontSize: 18,
            color: palette.textPrimary,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: palette.border),
        ),
      ),
      body: FutureBuilder<Bootstrap>(
        future: _future,
        builder: (BuildContext context, AsyncSnapshot<Bootstrap> snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const LoadingView();
          }
          if (snapshot.hasError) {
            return StateMessage(
              icon: Icons.cloud_off_outlined,
              title: 'تعذر تحميل الأسئلة',
              body: 'تحقق من الاتصال ثم أعد المحاولة.',
              actionLabel: 'إعادة المحاولة',
              onAction: () => setState(
                () => _future = SiteRepository.bootstrap(refresh: true),
              ),
            );
          }
          final List<SiteFaq> faqs = snapshot.data!.faqs;
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.x4) + bottomInset(context),
            children: <Widget>[
              Container(
                padding: const EdgeInsets.all(AppSpacing.x4),
                decoration: BoxDecoration(
                  color: palette.primaryContainer,
                  borderRadius: BorderRadius.circular(AppRadius.sheet),
                ),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            'مركز المساعدة',
                            style: AppTypography.label.copyWith(
                              color: palette.onPrimaryContainer.withValues(
                                alpha: 0.8,
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.x1),
                          Text(
                            'الأسئلة الشائعة',
                            style: AppTypography.headline.copyWith(
                              color: palette.onPrimaryContainer,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.x1),
                          Text(
                            'منظومة واحدة | علامة واحدة | وعد واحد: راحتك',
                            style: AppTypography.caption.copyWith(
                              color: palette.onPrimaryContainer.withValues(
                                alpha: 0.8,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: AppSpacing.x3),
                    Image.asset('assets/brand/logo.png', width: 64, height: 64),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.x6),
              if (faqs.isEmpty)
                const StateMessage(
                  icon: Icons.help_outline,
                  title: 'لا توجد أسئلة بعد',
                  body: 'راسلنا من صفحة التواصل بأي سؤال.',
                )
              else
                Material(
                  color: palette.surfaceRaised,
                  clipBehavior: Clip.antiAlias,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.sheet),
                    side: BorderSide(color: palette.border),
                  ),
                  child: Column(
                    children: <Widget>[
                      for (int index = 0; index < faqs.length; index++) ...[
                        if (index > 0)
                          Divider(color: palette.border, height: 1),
                        _FaqRow(
                          question: faqs[index].question,
                          answer: faqs[index].answer,
                          expanded: _open.contains(index),
                          onTap: () => setState(() {
                            if (!_open.add(index)) {
                              _open.remove(index);
                            }
                          }),
                        ),
                      ],
                    ],
                  ),
                ),
              const SizedBox(height: AppSpacing.x6),
              AppBand(
                child: Column(
                  children: <Widget>[
                    Text(
                      'لم تجد إجابتك؟',
                      style: AppTypography.titleLarge.copyWith(
                        color: palette.textPrimary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.x1),
                    Text(
                      'فريقنا يرد على واتساب خلال ساعات العمل، أو راسلنا من صفحة التواصل.',
                      textAlign: TextAlign.center,
                      style: AppTypography.body.copyWith(
                        color: palette.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.x4),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: AppButton(
                            label: 'واتساب',
                            icon: Icons.chat_bubble_outline,
                            onPressed: () =>
                                Links.whatsapp(snapshot.data!.whatsappNumber),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.x2),
                        Expanded(
                          child: AppButton(
                            label: 'تواصل معنا',
                            variant: AppButtonVariant.outline,
                            onPressed: () => context.push(AppRoutes.contact),
                          ),
                        ),
                      ],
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

final class _FaqRow extends StatelessWidget {
  const _FaqRow({
    required this.question,
    required this.answer,
    required this.expanded,
    required this.onTap,
  });

  final String question;
  final String answer;
  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.x3),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: palette.surfaceSunken,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.help_outline,
                    size: 18,
                    color: palette.primary,
                  ),
                ),
                const SizedBox(width: AppSpacing.x3),
                Expanded(
                  child: Text(
                    question,
                    style: AppTypography.title.copyWith(
                      fontFamily: AppTypography.displayFamily,
                      color: palette.textPrimary,
                    ),
                  ),
                ),
                AnimatedRotation(
                  turns: expanded ? 0.5 : 0,
                  duration: AppMotion.stateChange,
                  child: Icon(
                    Icons.expand_more,
                    size: AppSize.iconLarge,
                    color: palette.textSecondary,
                  ),
                ),
              ],
            ),
            AnimatedCrossFade(
              firstChild: const SizedBox.shrink(),
              secondChild: Padding(
                padding: const EdgeInsetsDirectional.only(
                  start: AppSpacing.x1,
                  end: AppSpacing.x1,
                  top: AppSpacing.x1,
                ),
                child: Text(
                  answer,
                  style: AppTypography.body.copyWith(
                    color: palette.textSecondary,
                    height: 1.8,
                  ),
                ),
              ),
              crossFadeState: expanded
                  ? CrossFadeState.showSecond
                  : CrossFadeState.showFirst,
              duration: AppMotion.stateChange,
            ),
          ],
        ),
      ),
    );
  }
}
