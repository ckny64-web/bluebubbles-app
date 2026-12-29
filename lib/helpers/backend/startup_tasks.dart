import 'dart:async';

import 'package:bluebubbles/services/services.dart';
import 'package:bluebubbles/utils/logger/logger.dart';
import 'package:flutter/foundation.dart';

class StartupTasks {

  static final Completer<void> uiReady = Completer<void>();

  static Future<void> waitForUI() async {
    await uiReady.future;
  }

  static Future<void> initStartupServices() async {
    debugPrint("Initializing startup services...");
    
    // First, initialize the filesystem service as it's used by other necessary services
    await fs.init();

    // Initialize the logger so we can start logging things immediately
    await Logger.init();
    Logger.debug("Initializing startup services...");

    // Setup the settings service
    await ss.init();

    ss.getFcmData();

    // We then have to initialize all the services that the app will use.
    await ls.init();
    await ts.init();
    await notif.init();
  }

  static Future<void> onStartup() async {
    if (!ss.settings.finishedSetup.value) return;

    chats.init();
    socket;

    // Fetch server details for the rest of the app.
    // We only need to fetch it on startup since the metadata shouldn't change.
    await ss.getServerDetails(refresh: true);

    // Only register FCM device on startup
    await fcm.registerDevice();

    // We don't need to check for updates immediately, so delay it so other
    // code has a chance to run and we don't block the UI thread.
    Future.delayed(const Duration(seconds: 30), () {
      try {
        ss.checkServerUpdate();
      } catch (ex, stack) {
        Logger.warn("Failed to check for server update!", error: ex, trace: stack);
      }

      try {
        ss.checkClientUpdate();
      } catch (ex, stack) {
        Logger.warn("Failed to check for client update!", error: ex, trace: stack);
      }
    });

  }
}
