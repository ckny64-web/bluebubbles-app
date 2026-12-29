import 'package:bluebubbles/services/services.dart';

/// Take the passed [address] or serverAddress from Settings
/// and sanitize it, making sure it includes an http schema
String? sanitizeServerAddress({String? address}) {
  String serverAddress = address ?? http.origin;

  String sanitized = serverAddress.replaceAll('"', "").trim();
  if (sanitized.isEmpty) return null;

  Uri? uri = Uri.tryParse(sanitized);
  if (uri?.scheme.isEmpty ?? false) {
    if (sanitized.contains("ngrok.io") || sanitized.contains("trycloudflare.com") || sanitized.contains("zrok.io")) {
      uri = Uri.tryParse("https://$sanitized");
    } else {
      uri = Uri.tryParse("http://$sanitized");
    }
  }

  return uri.toString();
}

Future<int> getOrCreateUniqueId() async {
  int uniqueId = ss.settings.firstFcmRegisterDate.value;
  if (uniqueId == 0) {
    uniqueId = (DateTime.now().millisecondsSinceEpoch / 1000).round();
    ss.settings.firstFcmRegisterDate.value = uniqueId;
    await ss.settings.saveOne('firstFcmRegisterDate');
  }

  return uniqueId;
}

