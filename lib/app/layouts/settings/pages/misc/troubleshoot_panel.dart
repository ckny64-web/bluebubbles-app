import 'package:bluebubbles/app/layouts/settings/widgets/content/log_level_selector.dart';
import 'package:bluebubbles/helpers/helpers.dart';
import 'package:bluebubbles/app/layouts/settings/widgets/settings_widgets.dart';
import 'package:bluebubbles/app/wrappers/stateful_boilerplate.dart';
import 'package:bluebubbles/services/services.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TroubleshootPanel extends StatefulWidget {
  @override
  State<StatefulWidget> createState() => _TroubleshootPanelState();
}

class _TroubleshootPanelState extends OptimizedState<TroubleshootPanel> {
  final RxnBool resyncingHandles = RxnBool();
  final RxnBool resyncingChats = RxnBool();

  @override
  Widget build(BuildContext context) {
    return SettingsScaffold(
        title: "Developer Tools",
        initialHeader: "Contacts",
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
                    SettingsTile(
                      onTap: () async {
                        final RxList<String> log = <String>[].obs;
                        showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                                  backgroundColor:
                                      context.theme.colorScheme.surface,
                                  contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 20),
                                  titlePadding:
                                      const EdgeInsets.only(top: 15),
                                  title: Text("Fetching contacts...",
                                      style:
                                          context.theme.textTheme.titleLarge),
                                  content: Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: SizedBox(
                                      width: ns.width(context) * 4 / 5,
                                      height: context.height * 1 / 3,
                                      child: Container(
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(25),
                                          color: context
                                              .theme.colorScheme.background,
                                        ),
                                        padding: const EdgeInsets.all(10),
                                        child: Obx(() => ListView.builder(
                                              physics:
                                                  const AlwaysScrollableScrollPhysics(
                                                      parent:
                                                          BouncingScrollPhysics()),
                                              itemBuilder: (context, index) {
                                                return Text(
                                                  log[index],
                                                  style: TextStyle(
                                                    color: context
                                                        .theme
                                                        .colorScheme
                                                        .onBackground,
                                                    fontSize: 10,
                                                  ),
                                                );
                                              },
                                              itemCount: log.length,
                                            )),
                                      ),
                                    ),
                                  ),
                                ));
                        await cs.fetchNetworkContacts(logger: (newLog) {
                          log.add(newLog);
                        });
                      },
                      leading: const SettingsLeadingIcon(
                        iosIcon: CupertinoIcons.group,
                        materialIcon: Icons.contacts,
                      ),
                      title: "Fetch Contacts With Verbose Logging",
                      subtitle:
                          "This will fetch contacts from the server with extra info to help devs debug contacts issues",
                    ),
                  ],
                ),
                SettingsHeader(
                    iosSubtitle: iosSubtitle,
                    materialSubtitle: materialSubtitle,
                    text: "Logging"),
                SettingsSection(backgroundColor: tileColor, children: [
                  const LogLevelSelector(),
                ]),
                SettingsHeader(
                  iosSubtitle: iosSubtitle,
                  materialSubtitle: materialSubtitle,
                  text: "Troubleshooting"),
                SettingsSection(
                  backgroundColor: tileColor,
                  children: [
                    SettingsTile(
                        onTap: () async {
                          await ss.prefs.remove("lastOpenedChat");
                          showSnackbar("Success", "Successfully cleared the last opened chat!");
                        },
                        leading: const SettingsLeadingIcon(
                          iosIcon: CupertinoIcons.rectangle_badge_xmark,
                          materialIcon: Icons.folder_delete_outlined,
                          containerColor: Colors.orange,
                        ),
                        title: "Clear Last Opened Chat",
                        subtitle: "Use this if you are experiencing the app opening an incorrect chat"
                    )
                  ]),
              ],
            ),
          ),
        ]);
  }
}
