import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/data/site_repository.dart';
import '../../core/design_system/components/app_button.dart';
import '../../core/design_system/components/app_card.dart';
import '../../core/design_system/components/app_scaffold.dart';
import '../../core/design_system/components/section_header.dart';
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
      appBar: AppBar(title: const Text('الأسئلة الشائعة')),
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
            padding:
                const EdgeInsets.only(top: AppSpacing.x2) +
                bottomInset(context),
            children: <Widget>[
              const SectionHeader(
                title: 'الأسئلة الشائعة',
                subtitle: 'منظومة واحدة | علامة واحدة | وعد واحد: راحتك',
                centered: true,
              ),
              if (faqs.isEmpty)
                const StateMessage(
                  icon: Icons.help_outline,
                  title: 'لا توجد أسئلة بعد',
                  body: 'راسلنا من صفحة التواصل بأي سؤال.',
                )
              else
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.x4,
                  ),
                  child: AppCard(
                    padding: EdgeInsets.zero,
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
                ),
              const SizedBox(height: AppSpacing.x5),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.x4),
                child: AppBand(
                  child: Column(
                    children: <Widget>[
                      Text(
                        'لم تجد إجابتك؟',
                        style: AppTypography.title.copyWith(
                          color: palette.textPrimary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.x1),
                      Text(
                        'فريقنا يرد على واتساب خلال ساعات العمل، أو راسلنا من صفحة التواصل.',
                        textAlign: TextAlign.center,
                        style: AppTypography.caption.copyWith(
                          color: palette.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.x4),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: AppButton(
                              label: 'واتساب',
                              onPressed: () => Links.whatsapp('966500000000'),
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
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.x4,
          vertical: AppSpacing.x3 + 2,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(
                  Icons.help_outline,
                  size: AppSize.iconMedium,
                  color: palette.primary,
                ),
                const SizedBox(width: AppSpacing.x3),
                Expanded(
                  child: Text(
                    question,
                    style: AppTypography.body.copyWith(
                      color: palette.textPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Icon(
                  expanded ? Icons.expand_less : Icons.expand_more,
                  size: AppSize.iconMedium,
                  color: palette.textSecondary,
                ),
              ],
            ),
            AnimatedCrossFade(
              firstChild: const SizedBox.shrink(),
              secondChild: Padding(
                padding: const EdgeInsetsDirectional.only(
                  start: AppSize.iconMedium + AppSpacing.x3,
                  top: AppSpacing.x2,
                ),
                child: Text(
                  answer,
                  style: AppTypography.caption.copyWith(
                    color: palette.textSecondary,
                    height: 1.9,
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
