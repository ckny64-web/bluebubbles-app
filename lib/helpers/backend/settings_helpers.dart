import 'package:bluebubbles/helpers/network/network_helpers.dart';
import 'package:bluebubbles/services/services.dart';
import 'package:bluebubbles/utils/logger/logger.dart';

Future<bool> saveNewServerUrl(
  String newServerUrl,
  {
    bool restartSocket = true,
    bool force = false,
    List<String> saveAdditionalSettings = const []
  }
) async {
  String sanitized = sanitizeServerAddress(address: newServerUrl)!;
  if (force || sanitized != ss.settings.serverAddress.value) {
    ss.settings.serverAddress.value = sanitized;

    await ss.settings.saveMany(["serverAddress", ...saveAdditionalSettings]);

    
    try {
      if (restartSocket) {
        socket.restartSocket();
      }
    } catch (e, stack) {
      Logger.error("Failed to restart socket!", error: e, trace: stack);
    }

    return true;
  }

  return false;
}

Future<void> clearServerUrl(
  {
    List<String> saveAdditionalSettings = const []
  }
) async {
  ss.settings.serverAddress.value = "";
  await ss.settings.saveMany(["serverAddress", ...saveAdditionalSettings]);

}
