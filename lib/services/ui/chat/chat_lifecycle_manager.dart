import 'dart:async';

import 'package:bluebubbles/database/models.dart';
import 'package:bluebubbles/services/services.dart';

class ChatLifecycleManager {
  late Chat chat;
  late final StreamSubscription sub;
  late final StreamSubscription sub2;

  bool isActive = false;
  bool isAlive = false;
  ConversationViewController? controller;

  ChatLifecycleManager(this.chat) {
    sub = WebListeners.chatUpdate.listen((_chat) {
      if (_chat.guid != chat.guid) return;
      chats.updateChat(_chat, shouldSort: false);
      chat = _chat.merge(chat);
    });
    sub2 = WebListeners.newMessage.listen((tuple) {
      final message = tuple.item1;
      final _chat = tuple.item2;
      if (_chat?.guid == chat.guid &&
          (chat.latestMessage.dateCreated!.millisecondsSinceEpoch == 0 || message.dateCreated!.isAfter(chat.latestMessage.dateCreated!))) {
        chats.updateChat(_chat!, shouldSort: true);
        chat = _chat.merge(chat);
        chat.latestMessage = message;
      }
    });
  }
}
