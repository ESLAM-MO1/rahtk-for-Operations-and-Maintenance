import 'package:flutter/material.dart';
import 'package:flutter_chat_core/flutter_chat_core.dart';
import 'package:flutter_chat_ui/flutter_chat_ui.dart';
import 'package:forui/forui.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../../core/localization/strings.dart';

final class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

final class _ChatScreenState extends State<ChatScreen> {
  final InMemoryChatController _chatController = InMemoryChatController();
  final Uuid _uuid = const Uuid();

  @override
  void dispose() {
    _chatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FScaffold(
      header: FHeader.nested(
        title: const Text(Strings.supportChat),
        prefixes: <Widget>[FHeaderAction.back(onPress: () => context.pop())],
      ),
      child: Chat(
        currentUserId: 'me',
        resolveUser: (id) async => User(
          id: id,
          name: id == 'me' ? Strings.appName : Strings.supportAgent,
        ),
        chatController: _chatController,
        onMessageSend: (text) async {
          await _chatController.insertMessage(
            Message.text(
              id: _uuid.v4(),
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
