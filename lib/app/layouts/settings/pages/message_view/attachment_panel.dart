import 'package:bluebubbles/app/layouts/settings/widgets/settings_widgets.dart';
import 'package:bluebubbles/app/wrappers/stateful_boilerplate.dart';
import 'package:bluebubbles/services/services.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AttachmentPanel extends StatefulWidget {
  @override
  State<StatefulWidget> createState() => _AttachmentPanelState();
}

class _AttachmentPanelState extends OptimizedState<AttachmentPanel> {
  @override
  Widget build(BuildContext context) {
    return SettingsScaffold(
        title: "Attachments & Media",
        initialHeader: "Download & Save",
        iosSubtitle: iosSubtitle,
        materialSubtitle: materialSubtitle,
        tileColor: tileColor,
        headerColor: headerColor,
        bodySlivers: [
          SliverList(
            delegate: SliverChildListDelegate(
              <Widget>[
                SettingsSection(
                  backgroundColor: tileColor,
                  children: [
                    Obx(() => SettingsSwitch(
                          onChanged: (bool val) {
                            ss.settings.autoDownload.value = val;
                            saveSettings();
                          },
                          initialVal: ss.settings.autoDownload.value,
                          title: "Auto-download Attachments",
                          subtitle: "Automatically downloads new attachments from the server and caches them internally",
                          backgroundColor: tileColor,
                          isThreeLine: true,
                        )),
                    const SettingsDivider(padding: EdgeInsets.only(left: 16.0)),
                    Obx(() => SettingsSwitch(
                          onChanged: (bool val) {
                            ss.settings.onlyWifiDownload.value = val;
                            saveSettings();
                          },
                          initialVal: ss.settings.onlyWifiDownload.value,
                          title: "Only Auto-download Attachments on WiFi",
                          backgroundColor: tileColor,
                        )),
                  ],
                ),
                SettingsHeader(
                    iosSubtitle: iosSubtitle,
                    materialSubtitle: materialSubtitle,
                    text: "Video Mute Behavior"),
                SettingsSection(
                  backgroundColor: tileColor,
                  children: [
                    const SettingsSubtitle(
                      subtitle: "Set where videos start playing muted",
                      bottomPadding: false,
                    ),
                    Obx(() => SettingsSwitch(
                          onChanged: (bool val) {
                            ss.settings.startVideosMuted.value = val;
                            saveSettings();
                          },
                          initialVal: ss.settings.startVideosMuted.value,
                          title: "Mute in Attachment Preview",
                          backgroundColor: tileColor,
                        )),
                    const SettingsDivider(padding: EdgeInsets.only(left: 16.0)),
                    Obx(() => SettingsSwitch(
                          onChanged: (bool val) {
                            ss.settings.startVideosMutedFullscreen.value = val;
                            saveSettings();
                          },
                          initialVal: ss.settings.startVideosMutedFullscreen.value,
                          title: "Mute in Fullscreen Player",
                          backgroundColor: tileColor,
                        )),
                  ],
                ),
              ],
            ),
          ),
        ]);
  }

  void saveSettings() {
    ss.saveSettings();
  }
}
