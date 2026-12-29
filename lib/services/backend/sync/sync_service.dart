import 'dart:async';

import 'package:bluebubbles/database/models.dart';
import 'package:bluebubbles/utils/logger/logger.dart';
import 'package:bluebubbles/services/services.dart';
import 'package:get/get.dart' hide Response;

SyncService sync = Get.isRegistered<SyncService>() ? Get.find<SyncService>() : Get.put(SyncService());

class SyncService extends GetxService {
  int numberOfMessagesPerPage = 25;
  bool skipEmptyChats = true;
  bool saveToDownloads = false;
  final RxBool isIncrementalSyncing = false.obs;

  FullSyncManager? _manager;
  FullSyncManager? get fullSyncManager => _manager;

  Future<void> startFullSync() async {
    // Set the last sync date (for incremental, even though this isn't incremental)
    // We won't try an incremental sync until the last (full) sync date is set
    ss.settings.lastIncrementalSync.value = DateTime.now().millisecondsSinceEpoch;
    await ss.saveSettings();

    _manager = FullSyncManager(
        messageCount: numberOfMessagesPerPage.toInt(),
        skipEmptyChats: skipEmptyChats,
        saveLogs: saveToDownloads
    );
    await _manager!.start();
  }

  Future<void> startIncrementalSync() async {
    isIncrementalSyncing.value = true;

    final contacts = <Contact>[];
    final result = await _incrementalSync();
    if (result.isNotEmpty && (result.first.isNotEmpty || result.last.isNotEmpty)) {
      contacts.addAll(cs.contacts);
    }
    cs.completeContactsRefresh(contacts, reloadUI: result);

    isIncrementalSyncing.value = false;
  }
}

Future<List<List<int>>> _incrementalSync() async {
  try {

    int syncStart = ss.settings.lastIncrementalSync.value;
    int startRowId = ss.settings.lastIncrementalSyncRowId.value;
    final incrementalSyncManager = IncrementalSyncManager(
      startTimestamp: syncStart, startRowId: startRowId, saveMarker: true);
    await incrementalSyncManager.start();
    chats.sort();
  } catch (ex, s) {
    Logger.error('Incremental sync failed!', error: ex, trace: s);
  }
  Logger.info('Starting contact refresh');
  try {
    final refreshedItems = await cs.refreshContacts();
    Logger.info('Finished contact refresh, shouldRefresh $refreshedItems');
    return refreshedItems;
  } catch (ex, stack) {
    Logger.error('Contacts refresh failed!', error: ex, trace: stack);
    return [];
  }
}