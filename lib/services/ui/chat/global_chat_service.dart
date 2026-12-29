import 'package:bluebubbles/database/models.dart';
import 'package:bluebubbles/services/services.dart';
import 'package:collection/collection.dart';
import 'package:get/get.dart';

// ignore: library_private_types_in_public_api, non_constant_identifier_names
_GlobalChatService GlobalChatService = Get.isRegistered<_GlobalChatService>() ? Get.find<_GlobalChatService>() : Get.put(_GlobalChatService());

/// Tracks the unread and mute state of each chat.
///
/// There is no local database on web, so the state comes from the loaded chats and is
/// kept up to date by [WebListeners], which [Chat.save] notifies.
class _GlobalChatService extends GetxService {
  final RxInt unreadCount = 0.obs;

  // Plain maps, as entries are added lazily while widgets are building
  final Map<String, RxBool> _unreadStates = {};
  final Map<String, RxnString> _muteStates = {};

  RxBool unreadState(String chatGuid) =>
      _unreadStates.putIfAbsent(chatGuid, () => RxBool(_findChat(chatGuid)?.hasUnreadMessage ?? false));

  RxnString muteState(String chatGuid) =>
      _muteStates.putIfAbsent(chatGuid, () => RxnString(_findChat(chatGuid)?.muteType));

  Chat? _findChat(String chatGuid) => chats.chats.firstWhereOrNull((e) => e.guid == chatGuid);

  @override
  void onInit() {
    super.onInit();
    WebListeners.newChat.listen(_updateChat);
    WebListeners.chatUpdate.listen(_updateChat);
  }

  void _updateChat(Chat chat) {
    unreadState(chat.guid).value = chat.hasUnreadMessage ?? false;
    muteState(chat.guid).value = chat.muteType;
    unreadCount.value = _unreadStates.values.where((e) => e.value).length;
  }
}
