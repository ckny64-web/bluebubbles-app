import 'dart:async';

import 'package:bluebubbles/services/services.dart';
import 'package:get/get.dart' hide Response;

class NetworkTasks {
  static Future<void> onConnect() async {
    if (ss.settings.finishedSetup.value) {
      await sync.startIncrementalSync();

      if (chats.chats.isEmpty) {
        Get.reload<ChatsService>(force: true);
        await chats.init();
      }

      if (cs.contacts.isEmpty) {
        await cs.refreshContacts();
      }
    }
  }

  static Future<void> detectLocalhost({bool createSnackbar = false}) async {
    http.originOverride = null;
    return;
  }
}
