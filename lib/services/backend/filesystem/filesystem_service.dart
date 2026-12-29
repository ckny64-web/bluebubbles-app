import 'package:bluebubbles/helpers/helpers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:idb_shim/idb.dart' as idb;
import 'package:idb_shim/idb_browser.dart' hide Database;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:slugify/slugify.dart';
import 'package:universal_io/io.dart';

FilesystemService fs = Get.isRegistered<FilesystemService>() ? Get.find<FilesystemService>() : Get.put(FilesystemService());

class FilesystemService extends GetxService {
  late Directory appDocDir;
  late final PackageInfo packageInfo;
  late final idb.Database webDb;
  late final Uint8List noVideoPreviewIcon;
  late final Uint8List unplayableVideoIcon;
  final RxBool fontExistsOnDisk = false.obs;

  Future<String> get downloadsDirectory async {
    throw "Cannot get downloads directory on web!";
  }

  Future<void> init() async {
    packageInfo = await PackageInfo.fromPlatform();
  }

  void checkFont() async {
    final idbFactory = idbFactoryBrowser;
    idbFactory.open("BlueBubbles.db", version: 1, onUpgradeNeeded: (idb.VersionChangeEvent e) {
      final db = (e.target as idb.OpenDBRequest).result;
      if (!db.objectStoreNames.contains("BBStore")) {
        db.createObjectStore("BBStore");
      }
    }).then((_db) async {
      webDb = _db;
      final txn = webDb.transaction("BBStore", idb.idbModeReadOnly);
      final store = txn.objectStore("BBStore");
      Uint8List? bytes = await store.getObject("iosFont") as Uint8List?;
      await txn.completed;

      if (!isNullOrEmpty(bytes)) {
        fontExistsOnDisk.value = true;
        final fontLoader = FontLoader("Apple Color Emoji");
        final cachedFontBytes = ByteData.view(bytes!.buffer);
        fontLoader.addFont(
          Future<ByteData>.value(cachedFontBytes),
        );
        await fontLoader.load();
      }
    });
  }

  void deleteDB() {
    return;
  }

  String uriToFilename(String? uri, String? mimeType) {
    // Handle any unknown cases
    String? ext = mimeType != null ? mimeType.split('/')[1] : null;
    ext = (ext != null && ext.contains('+')) ? ext.split('+')[0] : ext;
    if (uri == null) return (ext != null) ? 'unknown.$ext' : 'unknown';

    // Get the filename
    String filename = uri;
    if (filename.contains('/')) {
      filename = filename.split('/').last;
    }

    // Get the extension
    if (filename.contains('.')) {
      List<String> split = filename.split('.');
      ext = split[1];
      filename = split[0];
    }

    // Slugify the filename
    filename = slugify(filename, delimiter: '_');

    // Rebuild the filename
    return (ext != null && ext.isNotEmpty) ? '$filename.$ext' : filename;
  }

  Future<String> saveToDownloads(File file) async {
    throw "Cannot save file on web!";
  }
}