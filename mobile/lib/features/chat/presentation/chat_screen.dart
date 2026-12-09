import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/design_system/components/app_field.dart';
import '../../../core/design_system/components/app_scaffold.dart';
import '../../../core/design_system/components/state_message.dart';
import '../../../core/design_system/tokens.dart';
import '../../../core/network/site_api.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/session/auth_state.dart';

final class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

final class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _input = TextEditingController();
  final ScrollController _scroll = ScrollController();
  List<ChatMessage> _messages = const <ChatMessage>[];
  bool _loading = true;
  bool _sending = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (!AuthState.loggedIn.value) {
      setState(() => _loading = false);
      return;
    }
    setState(() => _error = null);
    try {
      final List<ChatMessage> messages = await SiteApi().fetchMessages();
      if (mounted) {
        setState(() {
          _messages = messages;
          _loading = false;
        });
        _jumpToEnd();
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _error = error.toString().split(':').last.trim();
          _loading = false;
        });
      }
    }
  }

  void _jumpToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: AppMotion.screenTransition,
          curve: AppMotion.standard,
        );
      }
    });
  }

  Future<void> _send() async {
    final String text = _input.text.trim();
    if (text.isEmpty || _sending) {
      return;
    }
    setState(() => _sending = true);
    try {
      await SiteApi().sendMessage(text);
      _input.clear();
      await _load();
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
        setState(() => _sending = false);
      }
    }
  }

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    return ValueListenableBuilder<bool>(
      valueListenable: AuthState.loggedIn,
      builder: (BuildContext context, bool loggedIn, _) {
        return Scaffold(
          backgroundColor: palette.surface,
          resizeToAvoidBottomInset: false,
          appBar: AppBar(
            backgroundColor: palette.surface,
            title: const Text('دردشة الدعم'),
            actions: <Widget>[
              if (loggedIn)
                IconButton(
                  onPressed: _load,
                  icon: const Icon(Icons.refresh_rounded),
                  tooltip: 'تحديث',
                ),
            ],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(1),
              child: Container(height: 1, color: palette.border),
            ),
          ),
          body: !loggedIn
              ? StateMessage(
                  icon: Icons.lock_outline,
                  title: 'سجل الدخول للدردشة',
                  body: 'نربط محادثتك بحسابك حتى يتابعها فريق راحتك.',
                  actionLabel: 'تسجيل الدخول',
                  onAction: () => context.push(AppRoutes.auth),
                )
              : Column(
                  children: <Widget>[
                    Expanded(
                      child: _loading
                          ? const LoadingView()
                          : _error != null
                          ? StateMessage(
                              icon: Icons.cloud_off_outlined,
                              title: 'تعذر تحميل المحادثة',
                              body: _error!,
                              actionLabel: 'إعادة المحاولة',
                              onAction: _load,
                            )
                          : _messages.isEmpty
                          ? const StateMessage(
                              icon: Icons.forum_outlined,
                              title: 'ابدأ المحادثة',
                              body:
                                  'اكتب سؤالك وفريق راحتك يرد عليك في ساعات العمل.',
                            )
                          : ListView.builder(
                              controller: _scroll,
                              keyboardDismissBehavior:
                                  ScrollViewKeyboardDismissBehavior.onDrag,
                              padding: const EdgeInsets.fromLTRB(
                                AppSpacing.x4,
                                AppSpacing.x4,
                                AppSpacing.x4,
                                AppSpacing.x2,
                              ),
                              itemCount: _messages.length,
                              itemBuilder: (BuildContext context, int index) {
                                final ChatMessage message = _messages[index];
                                return _Bubble(message: message);
                              },
                            ),
                    ),
                    if (_error == null)
                      AnimatedPadding(
                        duration: AppMotion.stateChange,
                        curve: AppMotion.standard,
                        padding:
                            const EdgeInsets.fromLTRB(
                              AppSpacing.x4,
                              AppSpacing.x2,
                              AppSpacing.x4,
                              AppSpacing.x3,
                            ) +
                            bottomInset(context),
                        child: Container(
                          padding: const EdgeInsets.all(AppSpacing.x2),
                          decoration: BoxDecoration(
                            color: palette.surfaceRaised,
                            borderRadius: BorderRadius.circular(AppRadius.card),
                            border: Border.all(color: palette.border),
                            boxShadow: AppShadows.soft,
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: <Widget>[
                              Expanded(
                                child: AppTextField(
                                  controller: _input,
                                  hint: 'اكتب رسالتك...',
                                  maxLines: 4,
                                  textInputAction: TextInputAction.send,
                                  onSubmitted: (_) => _send(),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.x2),
                              IconButton.filled(
                                onPressed: _sending ? null : _send,
                                tooltip: 'إرسال',
                                icon: _sending
                                    ? SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: palette.onPrimary,
                                        ),
                                      )
                                    : const Icon(Icons.send_rounded),
                                style: IconButton.styleFrom(
                                  backgroundColor: palette.primary,
                                  foregroundColor: palette.onPrimary,
                                  disabledBackgroundColor: palette.primary
                                      .withValues(alpha: 0.45),
                                  disabledForegroundColor: palette.onPrimary,
                                  minimumSize: const Size(
                                    AppSize.touchTarget,
                                    AppSize.touchTarget,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.container,
                                    ),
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
      },
    );
  }
}

final class _Bubble extends StatelessWidget {
  const _Bubble({required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final RahtkPalette palette = Theme.of(context).extension<RahtkPalette>()!;
    final bool mine = !message.fromAdmin;
    final String time =
        '${message.createdAt.hour.toString().padLeft(2, '0')}:${message.createdAt.minute.toString().padLeft(2, '0')}';
    return Align(
      alignment: mine
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.78,
        ),
        margin: const EdgeInsets.only(bottom: AppSpacing.x3),
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.x3,
          AppSpacing.x2 + 2,
          AppSpacing.x3,
          AppSpacing.x2,
        ),
        decoration: BoxDecoration(
          color: mine ? palette.primary : palette.surfaceSunken,
          borderRadius: BorderRadiusDirectional.only(
            topStart: const Radius.circular(AppRadius.card),
            topEnd: const Radius.circular(AppRadius.card),
            bottomStart: Radius.circular(mine ? AppRadius.card : AppSpacing.x1),
            bottomEnd: Radius.circular(mine ? AppSpacing.x1 : AppRadius.card),
          ),
          boxShadow: mine ? null : AppShadows.soft,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            if (!mine)
              Text(
                'فريق راحتك',
                style: AppTypography.micro.copyWith(
                  color: palette.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            Text(
              message.body,
              style: AppTypography.body.copyWith(
                color: mine ? palette.onPrimary : palette.textPrimary,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              time,
              style: AppTypography.micro.copyWith(
                color: (mine ? palette.onPrimary : palette.textSecondary)
                    .withValues(alpha: 0.7),
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
