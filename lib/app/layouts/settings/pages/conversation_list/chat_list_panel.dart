
import 'package:bluebubbles/helpers/helpers.dart';
import 'package:bluebubbles/app/layouts/settings/widgets/settings_widgets.dart';
import 'package:bluebubbles/app/wrappers/stateful_boilerplate.dart';
import 'package:bluebubbles/services/services.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ChatListPanel extends StatefulWidget {
  @override
  State<StatefulWidget> createState() => _ChatListPanelState();
}

class _ChatListPanelState extends OptimizedState<ChatListPanel> {
  @override
  Widget build(BuildContext context) {
    return SettingsScaffold(
        title: "Chat List",
        initialHeader: "Indicators",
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
                            ss.settings.showConnectionIndicator.value = val;
                            saveSettings();
                          },
                          initialVal: ss.settings.showConnectionIndicator.value,
                          title: "Show Connection Indicator",
                          subtitle: "Show a visual status indicator when the app is not connected to the server",
                          backgroundColor: tileColor,
                        )),
                    const SettingsDivider(padding: EdgeInsets.only(left: 16.0)),
                    Obx(() => SettingsSwitch(
                          onChanged: (bool val) {
                            ss.settings.showSyncIndicator.value = val;
                            saveSettings();
                          },
                          initialVal: ss.settings.showSyncIndicator.value,
                          title: "Show Sync Indicator in Chat List",
                          subtitle:
                              "Enables a small indicator at the top left to show when the app is syncing messages",
                          backgroundColor: tileColor,
                          isThreeLine: true,
                        )),
                    const SettingsDivider(padding: EdgeInsets.only(left: 16.0)),
                    Obx(() => SettingsSwitch(
                          onChanged: (bool val) {
                            ss.settings.statusIndicatorsOnChats.value = val;
                            saveSettings();
                          },
                          initialVal: ss.settings.statusIndicatorsOnChats.value,
                          title: "Message Status Indicators",
                          subtitle:
                              "Adds status indicators to the chat list for the sent / delivered / read status of your most recent message",
                          backgroundColor: tileColor,
                          isThreeLine: true,
                        )),
                  ],
                ),
                SettingsHeader(iosSubtitle: iosSubtitle, materialSubtitle: materialSubtitle, text: "Filtering"),
                SettingsSection(
                  backgroundColor: tileColor,
                  children: [
                    Obx(() => SettingsSwitch(
                          onChanged: (bool val) {
                            ss.settings.filteredChatList.value = val;
                            saveSettings();
                          },
                          initialVal: ss.settings.filteredChatList.value,
                          title: "Filtered Chat List",
                          subtitle:
                              "Filters the chat list based on parameters set in iMessage (usually this removes old, inactive chats)",
                          backgroundColor: tileColor,
                          isThreeLine: true,
                        )),
                    const SettingsDivider(padding: EdgeInsets.only(left: 16.0)),
                    Obx(() => SettingsSwitch(
                          onChanged: (bool val) {
                            ss.settings.filterUnknownSenders.value = val;
                            saveSettings();
                          },
                          initialVal: ss.settings.filterUnknownSenders.value,
                          title: "Filter Unknown Senders",
                          subtitle:
                              "Turn off notifications for senders who aren't in your contacts and sort them into a separate chat list",
                          backgroundColor: tileColor,
                          isThreeLine: true,
                        )),
                  ],
                ),
                SettingsHeader(iosSubtitle: iosSubtitle, materialSubtitle: materialSubtitle, text: "Appearance"),
                SettingsSection(
                  backgroundColor: tileColor,
                  children: [
                    Obx(() => SettingsSwitch(
                          onChanged: (bool val) {
                            ss.settings.hideDividers.value = val;
                            saveSettings();
                          },
                          initialVal: ss.settings.hideDividers.value,
                          title: "Hide Dividers",
                          backgroundColor: tileColor,
                          subtitle: "Hides dividers between tiles",
                        )),
                    const SettingsDivider(padding: EdgeInsets.only(left: 16.0)),
                    Obx(() => SettingsSwitch(
                          onChanged: (bool val) {
                            ss.settings.denseChatTiles.value = val;
                            saveSettings();
                          },
                          initialVal: ss.settings.denseChatTiles.value,
                          title: "Dense Conversation Tiles",
                          backgroundColor: tileColor,
                          subtitle: "Compresses chat tile size on the conversation list page",
                          isThreeLine: true,
                        )),
                    const SettingsDivider(padding: EdgeInsets.only(left: 16.0)),
                  ],
                ),
                SettingsHeader(iosSubtitle: iosSubtitle, materialSubtitle: materialSubtitle, text: "Misc"),
                Obx(() => SettingsSection(
                  backgroundColor: tileColor,
                  children: [
                    if (ss.settings.skin.value == Skins.iOS)
                      SettingsSwitch(
                          onChanged: (bool val) {
                            ss.settings.moveChatCreatorToHeader.value = val;
                            saveSettings();
                          },
                          initialVal: ss.settings.moveChatCreatorToHeader.value,
                          title: "Move Chat Creator Button to Header",
                          subtitle: "Replaces the floating button at the bottom to a fixed button at the top",
                          backgroundColor: tileColor,
                          isThreeLine: true,
                        ),
                  ],
                )),
              ],
            ),
          ),
        ]);
  }

  void saveSettings() {
    ss.saveSettings(ss.settings);
  }
}
