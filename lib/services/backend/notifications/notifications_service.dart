import 'dart:async';
import 'dart:convert';

import 'package:bluebubbles/database/models.dart';
import 'package:bluebubbles/helpers/helpers.dart';
import 'package:bluebubbles/services/services.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:universal_html/html.dart' show Notification;

NotificationsService notif =
    Get.isRegistered<NotificationsService>() ? Get.find<NotificationsService>() : Get.put(NotificationsService());

/// Shows notifications through the browser's Notification API
class NotificationsService extends GetxService {
  static const String _socketErrorTag = "socket-error";
  static const String _aliasesTag = "aliases-removed";

  StreamSubscription? countSub;
  final Map<String, Notification> _active = {};

  bool get hideContent => ss.settings.hideTextPreviews.value;

  Future<void> init() async {
    // watch for new messages and handle the notification
    countSub = WebListeners.newMessage.listen((tuple) {
      final activeChatFetching = cm.activeChat != null ? ms(cm.activeChat!.chat.guid).isFetching : false;
      if (ls.isAlive && !activeChatFetching && tuple.item2 != null) {
        MessageHelper.handleNotification(tuple.item1, tuple.item2!, findExisting: false);
      }
    });
  }

  @override
  void onClose() {
    countSub?.cancel();
    super.onClose();
  }

  /// Show a notification, replacing any other with the same [tag]
  void _show(String tag, String title, String body, {Uint8List? icon, Future<void> Function()? onClick}) {
    if (!Notification.supported || Notification.permission != "granted") return;
    final notification = Notification(
      title,
      body: body,
      tag: tag,
      icon: icon == null ? null : "data:image/png;base64,${base64Encode(icon)}",
    );
    if (onClick != null) notification.onClick.listen((_) => onClick());
    _active[tag] = notification;
  }

  void _close(String tag) => _active.remove(tag)?.close();

  Future<Uint8List> _defaultIcon() async =>
      (await rootBundle.load("assets/images/person64.png")).buffer.asUint8List();

  Future<void> createNotification(Chat chat, Message message) async {
    if (chat.shouldMuteNotification(message) || message.isFromMe!) return;
    final title = chat.isGroup ? chat.getTitle() : message.handle?.displayName ?? "Unknown";
    final text = hideContent ? "iMessage" : MessageHelper.getNotificationText(message);
    Uint8List icon = await avatarAsBytes(chat: chat, quality: 256);
    if (icon.isEmpty) icon = await _defaultIcon();
    _show(message.guid!, title, text, icon: icon, onClick: () => intents.openChat(chat.guid));
  }

  Future<void> createIncomingFaceTimeNotification(
      String? callUuid, String caller, Uint8List? chatIcon, bool isAudio) async {
    final text = "${callUuid == null ? "Incoming" : "Answer"} FaceTime ${isAudio ? 'Audio' : 'Video'} Call";
    _show(
      callUuid ?? caller,
      caller,
      text,
      icon: chatIcon ?? await _defaultIcon(),
      onClick: callUuid == null ? null : () => intents.answerFaceTime(callUuid),
    );
  }

  Future<void> clearFaceTimeNotification(String callUuid) async => _close(callUuid);

  Future<void> createSocketError() async =>
      _show(_socketErrorTag, 'Could not connect', 'Your server may be offline!');

  Future<void> clearSocketError() async => _close(_socketErrorTag);

  Future<void> createAliasesRemovedNotification(List<String> aliases) async {
    final text = aliases.length == 1
        ? "${aliases[0]} has been deregistered!"
        : "The following aliases have been deregistered:\n${aliases.join("\n")}";
    _show(_aliasesTag, "iMessage alias deregistered!", text);
  }

  Future<void> createFailedToSend(Chat chat, {bool scheduled = false}) async {
    _show(
      "failed-${chat.guid}",
      'Failed to send${scheduled ? " scheduled" : ""} message',
      scheduled ? 'Click to open scheduled messages list' : 'Click to see more details or retry',
      onClick: () => intents.openChat(scheduled ? "scheduled" : chat.guid),
    );
  }
}
