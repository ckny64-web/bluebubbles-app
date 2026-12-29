import 'package:bluebubbles/helpers/helpers.dart';
import 'package:bluebubbles/services/services.dart';
import 'package:get/get.dart';

/// Get an instance of our [CloudMessagingService]
CloudMessagingService fcm =
    Get.isRegistered<CloudMessagingService>() ? Get.find<CloudMessagingService>() : Get.put(CloudMessagingService());

/// Web only uses Firebase to look up the server's URL, using the `firebase_dart` package,
/// so there is no push token to register. This only records when that was first set up.
class CloudMessagingService extends GetxService {
  Future<void> registerDevice() async {
    if (!ss.settings.finishedSetup.value) return;
    await getOrCreateUniqueId();
  }
}
