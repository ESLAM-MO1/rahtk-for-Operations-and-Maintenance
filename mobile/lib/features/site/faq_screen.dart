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
            padding: const EdgeInsets.all(AppSpacing.x4) + bottomInset(context),
            children: <Widget>[
              Text(
                'الأسئلة الشائعة',
                textAlign: TextAlign.center,
                style: AppTypography.headline.copyWith(
                  color: palette.textPrimary,
                ),
              ),
              const SizedBox(height: AppSpacing.x1),
              Text(
                'منظومة واحدة | علامة واحدة | وعد واحد: راحتك',
                textAlign: TextAlign.center,
                style: AppTypography.caption.copyWith(
                  color: palette.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppSpacing.x4),
              if (faqs.isEmpty)
                const StateMessage(
                  icon: Icons.help_outline,
                  title: 'لا توجد أسئلة بعد',
                  body: 'راسلنا من صفحة التواصل بأي سؤال.',
                )
              else
                ExpansionPanelList(
                  elevation: 0,
                  expansionCallback: (int index, bool expanded) => setState(() {
                    if (!_open.add(index)) {
                      _open.remove(index);
                    }
                  }),
                  children: <ExpansionPanel>[
                    for (int index = 0; index < faqs.length; index++)
                      ExpansionPanel(
                        backgroundColor: palette.surfaceRaised,
                        canTapOnHeader: true,
                        headerBuilder: (BuildContext context, bool expanded) =>
                            Padding(
                              padding: const EdgeInsetsDirectional.only(
                                start: AppSpacing.x4,
                              ),
                              child: Align(
                                alignment: AlignmentDirectional.centerStart,
                                child: Text(
                                  faqs[index].question,
                                  style: AppTypography.body.copyWith(
                                    color: palette.textPrimary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ),
                        body: Padding(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.x4,
                            0,
                            AppSpacing.x4,
                            AppSpacing.x4,
                          ),
                          child: Text(
                            faqs[index].answer,
                            style: AppTypography.caption.copyWith(
                              color: palette.textSecondary,
                              height: 1.9,
                            ),
                          ),
                        ),
                        isExpanded: _open.contains(index),
                      ),
                  ],
                ),
              const SizedBox(height: AppSpacing.x5),
              AppBand(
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
            ],
          );
        },
      ),
    );
  }
}
