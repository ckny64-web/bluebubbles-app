import 'dart:convert';

import 'package:bluebubbles/database/models.dart';
import 'package:bluebubbles/services/services.dart';
import 'package:bluebubbles/helpers/helpers.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_size_getter/file_input.dart';
import 'package:image_size_getter/image_size_getter.dart' as isg;
import 'package:permission_handler/permission_handler.dart';
import 'package:universal_html/html.dart' as html;
import 'package:universal_io/io.dart';
import 'package:vcf_dart/vcf_dart.dart';
import 'package:video_thumbnail/video_thumbnail.dart';

AttachmentsService as = Get.isRegistered<AttachmentsService>() ? Get.find<AttachmentsService>() : Get.put(AttachmentsService());

class AttachmentsService extends GetxService {

  dynamic getContent(Attachment attachment, {String? path, bool? autoDownload, Function(PlatformFile)? onComplete}) {
    if (attachment.guid?.startsWith("temp") ?? false) {
      final sendProgress = ah.attachmentProgress.firstWhereOrNull((e) => e.item1 == attachment.guid);
      if (sendProgress != null) {
        return sendProgress;
      } else {
        return attachment;
      }
    }
    if (attachment.guid?.contains("demo") ?? false) {
      return PlatformFile(
        name: attachment.transferName!,
        path: null,
        size: attachment.totalBytes ?? 0,
        bytes: Uint8List.fromList([]),
      );
    }
    if (attachment.bytes == null && (autoDownload ?? ss.settings.autoDownload.value)) {
      return attachmentDownloader.startDownload(attachment, onComplete: onComplete);
    } else {
      return PlatformFile(
        name: attachment.transferName!,
        path: null,
        size: attachment.totalBytes ?? 0,
        bytes: attachment.bytes,
      );
    }
  }

  String createAppleLocation(double longitude, double latitude) {
    List<String> lines = [
      "BEGIN:VCARD",
      "VERSION:3.0",
      "PRODID:-//Apple Inc.//macOS 13.0//EN",
      "N:;Current Location;;;",
      "FN:Current Location",
      "URL;type=pref:https://maps.apple.com/?ll=$longitude\\,$latitude&q=$longitude\\,$latitude",
      "END:VCARD",
      "",
    ];
    return lines.join("\n");
  }

  String? parseAppleLocationUrl(String appleLocation) {
    final lines = appleLocation.split("\n");
    final line = lines.firstWhereOrNull((e) => e.contains("URL"));
    if (line != null) {
      return line.split("pref:").last;
    } else {
      return null;
    }
  }

  Contact parseAppleContact(String appleContact) {
    final contact = VCardStack.fromData(appleContact).items.first;
    final c = Contact(
      id: randomString(8),
      displayName: contact.findFirstProperty(VConstants.formattedName)?.values.firstOrNull ?? "Unknown",
      phones: contact.findFirstProperty(VConstants.phone)?.values ?? [],
      emails: contact.findFirstProperty(VConstants.email)?.values ?? [],
      structuredName: StructuredName(
        namePrefix: contact.findFirstProperty(VConstants.name)?.values.elementAtOrNull(3) ?? "",
        familyName: contact.findFirstProperty(VConstants.name)?.values.elementAtOrNull(0) ?? "",
        givenName: contact.findFirstProperty(VConstants.name)?.values.elementAtOrNull(1) ?? "",
        middleName: contact.findFirstProperty(VConstants.name)?.values.elementAtOrNull(2) ?? "",
        nameSuffix: contact.findFirstProperty(VConstants.name)?.values.elementAtOrNull(4) ?? "",
      ),
    );
    try {
      // contact_card.dart does real avatar parsing since no plugins can parse the photo correctly when the base64 is multiline
      c.avatar = (isNullOrEmpty(contact.findFirstProperty(VConstants.photo)?.values.firstOrNull) ? null : [0]) as Uint8List?;
    } catch (_) {}
    return c;
  }

  Future<void> saveToDisk(PlatformFile file, {bool isAutoDownload = false, bool isDocument = false}) async {
    final content = base64.encode(file.bytes!);
    // create a fake download element and "click" it
    html.AnchorElement(href: "data:application/octet-stream;charset=utf-16le;base64,$content")
      ..setAttribute("download", file.name)
      ..click();
  }

  Future<bool> canAutoDownload() async {
    final canSave = (await Permission.storage.request()).isGranted;
    if (!canSave) return false;
    if (!ss.settings.autoDownload.value) {
      return false;
    } else {
      if (!ss.settings.onlyWifiDownload.value) {
        return true;
      } else {
        List<ConnectivityResult> status = await (Connectivity().checkConnectivity());
        return status.contains(ConnectivityResult.wifi);
      }
    }
  }

  Future<void> redownloadAttachment(Attachment attachment, {Function(PlatformFile)? onComplete, Function()? onError}) async {

    Get.put(AttachmentDownloadController(
        attachment: attachment,
        onComplete: (file) => onComplete?.call(file),
        onError: onError
    ), tag: attachment.guid);
  }

  Future<Size> getImageSizing(String filePath, Attachment attachment) async {
    try {
      dynamic file = File(filePath);
      isg.Size size = await isg.ImageSizeGetter.getSizeAsync(AsyncInput(FileInput(file)));
      return Size(size.needRotate ? size.height.toDouble() : size.width.toDouble(), size.needRotate ? size.width.toDouble() : size.height.toDouble());
    } catch (ex) {
      return const Size(0, 0);
    }
  }

  Future<Uint8List?> getVideoThumbnail(String filePath, {bool useCachedFile = true}) async {
    final cachedFile = File("$filePath.thumbnail");
    if (useCachedFile) {
      try {
        return await cachedFile.readAsBytes();
      } catch (_) {}
    }

    final thumbnail = await VideoThumbnail.thumbnailData(
      video: filePath,
      imageFormat: ImageFormat.PNG,
      maxWidth: 128, // specify the width of the thumbnail, let the height auto-scaled to keep the source aspect ratio
      quality: 25,
    );

    if (!isNullOrEmpty(thumbnail) && useCachedFile) {
      await cachedFile.writeAsBytes(thumbnail!);
    }

    return thumbnail;
  }

  Future<Uint8List?> loadAndGetProperties(Attachment attachment, {bool onlyFetchData = false, String? actualPath, bool isPreview = false}) async {
    return null;
  }
}