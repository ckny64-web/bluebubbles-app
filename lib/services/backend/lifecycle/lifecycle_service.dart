import 'dart:ui' hide window;

import 'package:bluebubbles/services/services.dart';
import 'package:bluebubbles/helpers/helpers.dart';
import 'package:bluebubbles/utils/logger/logger.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:universal_html/html.dart' hide Platform;

LifecycleService ls = Get.isRegistered<LifecycleService>() ? Get.find<LifecycleService>() : Get.put(LifecycleService());

class LifecycleService extends GetxService with WidgetsBindingObserver {
  bool get isAlive => !(window.document.hidden ?? false);

  AppLifecycleState? get currentState => WidgetsBinding.instance.lifecycleState;

  List<AppLifecycleState> statesSinceLastResume = [];

  bool get wasPaused => statesSinceLastResume.contains(AppLifecycleState.paused);
  bool get wasHidden => statesSinceLastResume.contains(AppLifecycleState.inactive) || statesSinceLastResume.contains(AppLifecycleState.detached);
  bool get hasResumed => statesSinceLastResume.contains(AppLifecycleState.resumed);

  @override
  void onInit() {
    super.onInit();
    WidgetsBinding.instance.addObserver(this);
  }

  Future<void> init() async {
    Logger.debug("LifecycleService initialized");
  }

  @override
  void onClose() {
    WidgetsBinding.instance.removeObserver(this);
    super.onClose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) async {
    Logger.debug("App State changed to $state");

    // If the current state is resume, and we've already had a resume, remove all states up to the last resume.
    if (state == AppLifecycleState.resumed && statesSinceLastResume.contains(AppLifecycleState.resumed)) {
      // Remove states up to the last resume
      while (statesSinceLastResume.isNotEmpty && statesSinceLastResume.first != AppLifecycleState.resumed) {
        statesSinceLastResume.removeAt(0);
      }
    } else {
      statesSinceLastResume.add(state);
    }

    if (state == AppLifecycleState.resumed) {
      open();
    } else if (state != AppLifecycleState.inactive) {
      SystemChannels.textInput.invokeMethod('TextInput.hide').catchError((e, stack) {
        Logger.error("Error caught while hiding keyboard!", error: e, trace: stack);
      });
      close();
    }
  }

  void open() {
    cm.setActiveToAlive();
    if (cm.activeChat != null) {
      cm.activeChat!.chat.toggleHasUnread(false);
      ConversationViewController _cvc = cvc(cm.activeChat!.chat);
      if (!_cvc.showingOverlays && _cvc.editing.isEmpty) {
        _cvc.lastFocusedNode.requestFocus();
      }
    }

    if (http.originOverride == null) {
      NetworkTasks.detectLocalhost();
    }

  }

  void close() {
    cm.setActiveToDead();
    if (cm.activeChat != null) {
      ConversationViewController _cvc = cvc(cm.activeChat!.chat);
      _cvc.lastFocusedNode.unfocus();
    }
  }
}
