import 'package:adaptive_theme/adaptive_theme.dart';
import 'package:bluebubbles/helpers/helpers.dart';
import 'package:bluebubbles/app/layouts/settings/widgets/settings_widgets.dart';
import 'package:bluebubbles/app/wrappers/stateful_boilerplate.dart';
import 'package:bluebubbles/services/services.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart' hide Response;
import 'package:idb_shim/idb.dart';

class ThemingPanelController extends StatefulController {

  @override
  void onReady() async {
    super.onReady();
  }
}

class ThemingPanel extends CustomStateful<ThemingPanelController> {
  ThemingPanel() : super(parentController: Get.put(ThemingPanelController()));

  @override
  State<StatefulWidget> createState() => _ThemingPanelState();
}

class _ThemingPanelState extends CustomState<ThemingPanel, void, ThemingPanelController> {

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => SettingsScaffold(
        title: "Theming & Styles",
        initialHeader: "Appearance",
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
                    SettingsOptions<AdaptiveThemeMode>(
                      initial: AdaptiveTheme.of(context).mode,
                      onChanged: (val) {
                        if (val == null) return;
                        AdaptiveTheme.of(context).setThemeMode(val);
                        setState(() {});
                        eventDispatcher.emit('theme-update', null);
                      },
                      options: AdaptiveThemeMode.values,
                      textProcessing: (val) => val.toString().split(".").last,
                      title: "App Theme",
                      secondaryColor: headerColor,
                    ),
                    const SettingsDivider(padding: EdgeInsets.only(left: 16.0)),
                    Container(
                      padding: const EdgeInsets.only(left: 15, top: 10),
                      child: Text("Avatar Scale Factor", style: context.theme.textTheme.bodyLarge),
                    ),
                    Obx(() => SettingsSlider(
                        startingVal: ss.settings.avatarScale.value.toDouble(),
                        update: (double val) {
                          ss.settings.avatarScale.value = val;
                        },
                        onChangeEnd: (double val) {
                          saveSettings();
                        },
                        formatValue: ((double val) => val.toPrecision(2).toString()),
                        backgroundColor: tileColor,
                        min: 0.8,
                        max: 1.2,
                        divisions: 4
                    )),
                  ],
                ),
                SettingsHeader(
                    iosSubtitle: iosSubtitle,
                    materialSubtitle: materialSubtitle,
                    text: "Skin and Layout"),
                SettingsSection(
                  backgroundColor: tileColor,
                  children: [
                    Obx(() => SettingsOptions<Skins>(
                      initial: ss.settings.skin.value,
                      onChanged: (val) async {
                        if (val == null) return;
                        await cm.setAllInactive();
                        ss.settings.skin.value = val;
                        saveSettings();
                        setState(() {});
                        eventDispatcher.emit('theme-update', null);
                      },
                      options: Skins.values,
                      textProcessing: (val) => val.name,
                      capitalize: false,
                      title: "App Skin",
                      secondaryColor: headerColor,
                    )),
                    const SettingsDivider(padding: EdgeInsets.only(left: 16.0)),
                    Obx(() => SettingsSwitch(
                      onChanged: (bool val) {
                        ss.settings.tabletMode.value = val;
                        saveSettings();
                        // update the conversation view UI
                        eventDispatcher.emit('split-refresh', null);
                      },
                      initialVal: ss.settings.tabletMode.value,
                      title: "Tablet Mode",
                      backgroundColor: tileColor,
                      subtitle: "Enables tablet mode (split view) depending on screen width",
                      isThreeLine: true,
                    )),
                  ],
                ),
                SettingsHeader(
                    iosSubtitle: iosSubtitle,
                    materialSubtitle: materialSubtitle,
                    text: "Colors"),
                SettingsSection(
                  backgroundColor: tileColor,
                  children: [
                    Obx(() => SettingsSwitch(
                      onChanged: (bool val) {
                        ss.settings.colorfulAvatars.value = val;
                        saveSettings();
                      },
                      initialVal: ss.settings.colorfulAvatars.value,
                      title: "Colorful Avatars",
                      backgroundColor: tileColor,
                      subtitle: "Gives letter avatars a splash of color",
                    )),
                    const SettingsDivider(padding: EdgeInsets.only(left: 16.0)),
                    Obx(() => SettingsSwitch(
                      onChanged: (bool val) {
                        ss.settings.colorfulBubbles.value = val;
                        saveSettings();
                      },
                      initialVal: ss.settings.colorfulBubbles.value,
                      title: "Colorful Bubbles",
                      backgroundColor: tileColor,
                      subtitle: "Gives received message bubbles a splash of color",
                    )),
                  ],
                ),
                SettingsHeader(
                    iosSubtitle: iosSubtitle,
                    materialSubtitle: materialSubtitle,
                    text: "Text and Font"),
                  SettingsSection(
                    backgroundColor: tileColor,
                    children: [
                      Obx(() {
                        if (!fs.fontExistsOnDisk.value) {
                          return SettingsTile(
                            onTap: () async {
                              try {
                                final res = await FilePicker.platform.pickFiles(withData: true, type: FileType.custom, allowedExtensions: ["ttf"]);
                                if (res == null || res.files.isEmpty || res.files.first.bytes == null) return;

                                final txn = fs.webDb.transaction("BBStore", idbModeReadWrite);
                                final store = txn.objectStore("BBStore");
                                await store.put(res.files.first.bytes!, "iosFont");
                                await txn.completed;

                                final fontLoader = FontLoader("Apple Color Emoji");
                                final cachedFontBytes = ByteData.view(res.files.first.bytes!.buffer);
                                fontLoader.addFont(
                                  Future<ByteData>.value(cachedFontBytes),
                                );
                                await fontLoader.load();
                                fs.fontExistsOnDisk.value = true;
                                return showSnackbar("Notice", "Font loaded");
                              } catch (_) {
                                return showSnackbar("Error", "Failed to load font file. Please make sure it is a valid ttf and under 50mb.");
                              }
                            },
                            title:
                            "Upload Font File",
                            subtitle: "Upload your ttf emoji file into BlueBubbles",
                          );
                        } else {
                          return const SizedBox.shrink();
                        }
                      }),
                      Obx(() {
                        if (fs.fontExistsOnDisk.value) {
                          return SettingsTile(
                            onTap: () async {
                              final txn = fs.webDb.transaction("BBStore", idbModeReadWrite);
                              final store = txn.objectStore("BBStore");
                              await store.delete("iosFont");
                              await txn.completed;
                              fs.fontExistsOnDisk.value = false;
                              showSnackbar("Notice", "Font removed, restart the app for changes to take effect");
                            },
                            title: "Delete Emoji Font",
                          );
                        } else {
                          return const SizedBox.shrink();
                        }
                      }),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void saveSettings() {
    ss.saveSettings();
  }

  void showMonetDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Monet Theming Info", style: context.theme.textTheme.titleLarge),
        backgroundColor: context.theme.colorScheme.properSurface,
        content: Text(
            "Harmonize - Overwrites primary color and blends remainder of colors with the current theme colors\r\n"
                "Full - Overwrites primary, background, and accent colors, along with other minor colors.\r\n",
          style: context.theme.textTheme.bodyLarge,
        ),
        actions: [
          TextButton(
              child: Text("OK", style: context.theme.textTheme.bodyLarge!.copyWith(color: context.theme.colorScheme.primary)),
              onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      )
    );
  }
}
