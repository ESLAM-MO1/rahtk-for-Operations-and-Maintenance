import 'package:flutter/material.dart';
import 'package:flutter_chat_core/flutter_chat_core.dart';
import 'package:flutter_chat_ui/flutter_chat_ui.dart';
import 'package:getwidget/getwidget.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../../core/design_system/tokens.dart';
import '../../../core/localization/strings.dart';
import '../../../core/network/site_api.dart';
import '../../../core/session/session_store.dart';

final class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

final class _ChatScreenState extends State<ChatScreen> {
  final InMemoryChatController chatController = InMemoryChatController();
  final Uuid uuid = const Uuid();

  @override
  void initState() {
    super.initState();
    loadMessages();
  }

  Future<void> loadMessages() async {
    if (!SessionStore.isLoggedIn) {
      return;
    }
    final List<Map<String, dynamic>> messages = await SiteApi().fetchMessages();
    for (final Map<String, dynamic> message in messages) {
      await chatController.insertMessage(
        Message.text(
          id: uuid.v4(),
          authorId: message['authorRole'] == 'admin' ? 'admin' : 'me',
          text: message['body'] as String? ?? '',
          createdAt: DateTime.now(),
        ),
      );
    }
  }

  @override
  void dispose() {
    chatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceSunken,
      appBar: GFAppBar(
        backgroundColor: AppColors.primaryDeep,
        elevation: 0,
        leading: GFIconButton(
          icon: const Icon(
            Icons.arrow_forward,
            color: AppColors.onPrimary,
            size: 20,
          ),
          type: GFButtonType.transparent,
          onPressed: () => context.pop(),
        ),
        title: const GFTypography(
          text: Strings.supportChat,
          type: GFTypographyType.typo5,
          showDivider: false,
          textColor: AppColors.onPrimary,
          fontWeight: FontWeight.w700,
        ),
      ),
      body: Chat(
        currentUserId: 'me',
        resolveUser: (id) async => User(
          id: id,
          name: id == 'me' ? Strings.appName : Strings.supportAgent,
        ),
        chatController: chatController,
        onMessageSend: (text) async {
          if (SessionStore.isLoggedIn) {
            await SiteApi().sendMessage(text);
          }
          await chatController.insertMessage(
            Message.text(
              id: uuid.v4(),
              authorId: 'me',
              text: text,
              createdAt: DateTime.now(),
            ),
          );
        },
      ),
    );
  }
}
