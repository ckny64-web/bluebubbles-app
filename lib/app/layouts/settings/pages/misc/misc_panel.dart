import 'package:bluebubbles/helpers/types/classes/language_codes.dart';
import 'package:bluebubbles/services/services.dart';
import 'package:bluebubbles/helpers/helpers.dart';
import 'package:bluebubbles/app/layouts/settings/widgets/settings_widgets.dart';
import 'package:bluebubbles/app/wrappers/stateful_boilerplate.dart';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class MiscPanel extends StatefulWidget {
  @override
  State<StatefulWidget> createState() => _MiscPanelState();
}

class _MiscPanelState extends OptimizedState<MiscPanel> {
  @override
  Widget build(BuildContext context) {
    return SettingsScaffold(
      title: "Advanced",
      initialHeader: "Speed & Responsiveness",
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
                          ss.settings.highPerfMode.value = val;
                          saveSettings();
                        },
                        initialVal: ss.settings.highPerfMode.value,
                        title: "High Performance Mode",
                        subtitle: "Removes inline images and videos to boost performance on lower-end devices",
                        isThreeLine: true,
                        backgroundColor: tileColor,
                        leading: const SettingsLeadingIcon(
                            iosIcon: CupertinoIcons.speedometer,
                            materialIcon: Icons.speed_outlined,
                            containerColor: Colors.green),
                      )),
                  const SettingsDivider(),
                  Obx(() {
                    if (iOS) {
                      return const SettingsTile(
                        title: "Scroll Speed Multiplier",
                        subtitle: "Controls how fast scrolling occurs",
                        isThreeLine: true,
                        leading: SettingsLeadingIcon(
                            iosIcon: CupertinoIcons.arrow_up_down_square,
                            materialIcon: Icons.mouse_outlined,
                            containerColor: Colors.orange),
                      );
                    } else {
                      return const SizedBox.shrink();
                    }
                  }),
                  Obx(() {
                    if (iOS) {
                      return SettingsSlider(
                          startingVal: ss.settings.scrollVelocity.value,
                          update: (double val) {
                            ss.settings.scrollVelocity.value = double.parse(val.toStringAsFixed(2));
                          },
                          onChangeEnd: (double val) {
                            saveSettings();
                          },
                          formatValue: ((double val) => val.toStringAsFixed(2)),
                          backgroundColor: tileColor,
                          min: 0.20,
                          max: 1,
                          divisions: 8);
                    } else {
                      return const SizedBox.shrink();
                    }
                  }),
                ],
              ),
              SettingsHeader(iosSubtitle: iosSubtitle, materialSubtitle: materialSubtitle, text: "Networking"),
              SettingsSection(
                backgroundColor: tileColor,
                children: [
                  Obx(() => SettingsTile(
                        title: "API Timeout Duration",
                        subtitle:
                            "Controls the duration (in seconds) until a network request will time out.\nIncrease this setting if you have poor connection.",
                        isThreeLine: true,
                        leading: const SettingsLeadingIcon(
                            iosIcon: CupertinoIcons.stopwatch, materialIcon: Icons.timer, containerColor: Colors.red),
                        trailing: ss.settings.apiTimeout.value != 30000
                            ? ElevatedButton(
                                onPressed: () {
                                  ss.settings.apiTimeout.value = 30000;
                                  saveSettings();
                                },
                                child: const Text("Reset to Default"),
                              )
                            : null,
                      )),
                  Obx(() => SettingsSlider(
                      startingVal: ss.settings.apiTimeout.value / 1000,
                      update: (double val) {
                        ss.settings.apiTimeout.value = val.toInt() * 1000;
                      },
                      onChangeEnd: (double val) {
                        saveSettings();
                        http.dio = Dio(BaseOptions(
                          connectTimeout: const Duration(milliseconds: 15000),
                          receiveTimeout: Duration(milliseconds: ss.settings.apiTimeout.value),
                          sendTimeout: Duration(milliseconds: ss.settings.apiTimeout.value),
                        ));
                        http.dio.interceptors.add(ApiInterceptor());
                      },
                      backgroundColor: tileColor,
                      min: 5,
                      max: 60,
                      divisions: 11)),
                  Padding(
                    padding: const EdgeInsets.all(15),
                    child: Obx(() => Text(
                          "Note: Attachment uploads will timeout after ${ss.settings.apiTimeout.value ~/ 1000 * 12} seconds",
                          style: context.theme.textTheme.bodySmall!
                              .copyWith(color: context.theme.colorScheme.properOnSurface),
                        )),
                  ),
                  const SettingsDivider(padding: EdgeInsets.zero),
                  Obx(() => SettingsSwitch(
                        onChanged: (bool val) {
                          ss.settings.cancelQueuedMessages.toggle();
                          saveSettings();
                        },
                        initialVal: ss.settings.cancelQueuedMessages.value,
                        title: "Cancel Queued Messages on Failure",
                        subtitle: "Cancel messages queued to send in a chat if one fails before them",
                        backgroundColor: tileColor,
                        isThreeLine: true,
                        leading: const SettingsLeadingIcon(
                            iosIcon: CupertinoIcons.hand_raised,
                            materialIcon: Icons.back_hand_outlined,
                            containerColor: Colors.orange),
                      )),
                ],
              ),
              SettingsHeader(
                iosSubtitle: iosSubtitle,
                materialSubtitle: materialSubtitle,
                text: "Other",
              ),
              SettingsSection(
                backgroundColor: tileColor,
                children: [
                  Obx(() => SettingsSwitch(
                        onChanged: (bool val) {
                          ss.settings.replaceEmoticonsWithEmoji.value = val;
                          saveSettings();
                        },
                        initialVal: ss.settings.replaceEmoticonsWithEmoji.value,
                        title: "Replace Emoticons with Emoji",
                        subtitle: "Replace emoticons like :), :D, etc. with their corresponding emojis",
                        backgroundColor: tileColor,
                        leading: const SettingsLeadingIcon(
                            iosIcon: CupertinoIcons.smiley,
                            materialIcon: Icons.emoji_emotions_outlined,
                            containerColor: Colors.indigo),
                      )),
                  const SettingsDivider(),
                  Obx(() => SettingsSwitch(
                        onChanged: (bool val) {
                          ss.settings.spellcheck.value = val;
                          saveSettings();
                        },
                        initialVal: ss.settings.spellcheck.value,
                        title: "Enable Spellcheck",
                        backgroundColor: tileColor,
                        leading: const SettingsLeadingIcon(
                            iosIcon: CupertinoIcons.textformat_abc_dottedunderline,
                            materialIcon: Icons.spellcheck_outlined,
                            containerColor: Colors.cyan),
                      )),
                  Obx(() => ss.settings.spellcheck.value
                      ? SettingsOptions<(String, String)>(
                          useCupertino: false,
                          onChanged: (val) {
                            if (val == null) return;
                            ss.settings.spellcheckLanguage.value = val.$2;
                            saveSettings();
                          },
                          initial: languageNameAndCodes
                                  .firstWhereOrNull((l) => l.$2 == ss.settings.spellcheckLanguage.value) ??
                              ("Auto", "auto"),
                          options: [("Auto", "auto"), ...languageNameAndCodes],
                          title: 'Spellcheck Language',
                          textProcessing: (val) => val.$1,
                          capitalize: false,
                        )
                      : const SizedBox.shrink()),
                  const SettingsDivider(),
                  Obx(() => SettingsSwitch(
                        onChanged: (bool val) {
                          ss.settings.sendDelay.value = val ? 3 : 0;
                          saveSettings();
                        },
                        initialVal: !isNullOrZero(ss.settings.sendDelay.value),
                        title: "Send Delay",
                        subtitle:
                            "Adds a delay before sending a message to prevent accidental sends. During this time, you can cancel the message.",
                        backgroundColor: tileColor,
                        leading: const SettingsLeadingIcon(
                            iosIcon: CupertinoIcons.timer, materialIcon: Icons.timer, containerColor: Colors.green),
                      )),
                  Obx(() {
                    if (!isNullOrZero(ss.settings.sendDelay.value)) {
                      return SettingsSlider(
                          startingVal: ss.settings.sendDelay.toDouble(),
                          update: (double val) {
                            ss.settings.sendDelay.value = val.toInt();
                          },
                          onChangeEnd: (double val) {
                            saveSettings();
                          },
                          formatValue: ((double val) => "${val.toStringAsFixed(0)} sec"),
                          backgroundColor: tileColor,
                          min: 1,
                          max: 10,
                          divisions: 9);
                    } else {
                      return const SizedBox.shrink();
                    }
                  }),
                  const SettingsDivider(),
                  Obx(() => SettingsSwitch(
                        onChanged: (bool val) {
                          ss.settings.use24HrFormat.value = val;
                          saveSettings();
                        },
                        initialVal: ss.settings.use24HrFormat.value,
                        title: "Use 24 Hour Format for Times",
                        backgroundColor: tileColor,
                        leading: const SettingsLeadingIcon(
                            iosIcon: CupertinoIcons.clock,
                            materialIcon: Icons.access_time,
                            containerColor: Colors.blue),
                      )),
                  const SettingsDivider(),
                  Obx(() {
                    if (iOS) {
                      return const SettingsTile(
                        title: "Maximum Group Avatar Count",
                        subtitle: "Controls the maximum number of contact avatars in a group chat's widget",
                        isThreeLine: true,
                        leading: SettingsLeadingIcon(
                            iosIcon: CupertinoIcons.person_2,
                            materialIcon: Icons.people,
                            containerColor: Colors.purple),
                      );
                    } else {
                      return const SizedBox.shrink();
                    }
                  }),
                  Obx(() {
                    if (iOS) {
                      return SettingsSlider(
                        divisions: 3,
                        max: 5,
                        min: 3,
                        startingVal: ss.settings.maxAvatarsInGroupWidget.value.toDouble(),
                        update: (double val) {
                          ss.settings.maxAvatarsInGroupWidget.value = val.toInt();
                        },
                        onChangeEnd: (double val) {
                          saveSettings();
                        },
                        formatValue: ((double val) => val.toStringAsFixed(0)),
                        backgroundColor: tileColor,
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
    );
  }

  void saveSettings() {
    ss.saveSettings(ss.settings);
  }
}
