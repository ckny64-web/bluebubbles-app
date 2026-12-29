import 'package:adaptive_theme/adaptive_theme.dart';
import 'package:bluebubbles/app/layouts/conversation_details/dialogs/chat_sync_dialog.dart';
import 'package:bluebubbles/app/layouts/conversation_view/widgets/message/reply/reply_thread_popup.dart';
import 'package:bluebubbles/app/wrappers/stateful_boilerplate.dart';
import 'package:bluebubbles/helpers/helpers.dart';
import 'package:bluebubbles/app/layouts/settings/widgets/settings_widgets.dart';
import 'package:bluebubbles/database/models.dart';
import 'package:bluebubbles/services/services.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class ChatOptions extends StatefulWidget {
  const ChatOptions({super.key, required this.chat});

  final Chat chat;

  @override
  OptimizedState createState() => _ChatOptionsState();
}

class _ChatOptionsState extends OptimizedState<ChatOptions> {
  Chat get chat => widget.chat;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: AdaptiveTheme.of(context).theme,
      child: SliverToBoxAdapter(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 15.0, bottom: 5.0),
              child: Text("OPTIONS & ACTIONS",
                  style: context.theme.textTheme.bodyMedium!.copyWith(color: context.theme.colorScheme.outline)),
            ),
            SettingsSection(
              backgroundColor: tileColor,
              children: [
                if (iOS)
                  SettingsTile(
                      title: "View Bookmarks",
                      subtitle: "See your bookmarked messages",
                      backgroundColor: tileColor,
                      trailing: Padding(
                        padding: const EdgeInsets.only(right: 15.0),
                        child: Icon(iOS ? CupertinoIcons.bookmark : Icons.bookmark),
                      ),
                      onTap: () async {
                        showBookmarksThread(cvc(widget.chat), context);
                      }),
                SettingsTile(
                    title: "Fetch Chat Details",
                    subtitle: "Get the latest chat title and participants from the server",
                    backgroundColor: tileColor,
                    trailing: Padding(
                      padding: const EdgeInsets.only(right: 15.0),
                      child: Icon(iOS ? CupertinoIcons.chat_bubble : Icons.sms),
                    ),
                    onTap: () async {
                      await cm.fetchChat(chat.guid);
                      showSnackbar("Notice", "Fetched details!");
                    }),
                SettingsTile(
                  title: "Fetch More Messages",
                  subtitle: "Fetches up to 100 messages after the last message stored locally",
                  isThreeLine: true,
                  trailing: Padding(
                    padding: const EdgeInsets.only(right: 15.0),
                    child: Icon(iOS ? CupertinoIcons.cloud_download : Icons.file_download),
                  ),
                  onTap: () async {
                    await showDialog(
                      context: context,
                      barrierDismissible: false,
                      builder: (context) => ChatSyncDialog(
                        chat: chat,
                        withOffset: true,
                        initialMessage: "Fetching more messages...",
                        limit: 100,
                      ),
                    );
                  },
                ),
                SettingsTile(
                  title: "Sync Last 25 Messages",
                  subtitle: "Resyncs the 25 most recent messages from the server",
                  trailing: Padding(
                    padding: const EdgeInsets.only(right: 15.0),
                    child: Icon(iOS ? CupertinoIcons.arrow_counterclockwise : Icons.replay),
                  ),
                  onTap: () {
                    showDialog(
                      context: context,
                      barrierDismissible: false,
                      builder: (context) =>
                          ChatSyncDialog(chat: chat, initialMessage: "Resyncing messages...", limit: 25),
                    );
                  },
                ),
                if (chat.isGroup)
                  const SettingsDivider(),
                if (chat.isGroup)
                  SettingsSwitch(
                    title: "Lock Chat Name",
                    subtitle: "Keep the current chat name on this device, even if someone else in the chat changes it",
                    initialVal: chat.lockChatName,
                    onChanged: (value) {
                      chat.lockChatName = value;
                      chat.save(updateLockChatName: true);
                      setState(() {});
                    },
                  ),
                if (chat.isGroup)
                  SettingsSwitch(
                    title: "Lock Chat Icon",
                    subtitle: "Keep the current chat icon on this device, even if someone else in the chat changes it",
                    initialVal: chat.lockChatIcon,
                    onChanged: (value) {
                      chat.lockChatIcon = value;
                      chat.save(updateLockChatIcon: true);
                      setState(() {});
                    },
                  ),
                if (chat.isGroup) const SettingsDivider(),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
