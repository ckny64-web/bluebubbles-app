import 'dart:async';

import 'package:bluebubbles/app/layouts/conversation_details/dialogs/add_participant.dart';
import 'package:bluebubbles/app/layouts/conversation_details/widgets/chat_info.dart';
import 'package:bluebubbles/app/layouts/conversation_details/widgets/chat_options.dart';
import 'package:bluebubbles/helpers/helpers.dart';
import 'package:bluebubbles/app/layouts/conversation_details/widgets/contact_tile.dart';
import 'package:bluebubbles/app/layouts/settings/widgets/settings_widgets.dart';
import 'package:bluebubbles/app/wrappers/stateful_boilerplate.dart';
import 'package:bluebubbles/database/database.dart';
import 'package:bluebubbles/database/models.dart';
import 'package:bluebubbles/services/services.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class ConversationDetails extends StatefulWidget {
  final Chat chat;

  ConversationDetails({super.key, required this.chat});

  @override
  State<ConversationDetails> createState() => _ConversationDetailsState();
}

class _ConversationDetailsState extends OptimizedState<ConversationDetails> with WidgetsBindingObserver {
  List<Attachment> media = <Attachment>[];
  List<Attachment> docs = <Attachment>[];
  List<Attachment> locations = <Attachment>[];
  List<Message> links = [];
  bool showMoreParticipants = false;
  late Chat chat = widget.chat;
  late StreamSubscription sub;
  final RxList<String> selected = <String>[].obs;

  bool get shouldShowMore => chat.participants.length > 5;
  List<Handle> get clippedParticipants => showMoreParticipants
      ? chat.participants
      : chat.participants.take(5).toList();

  @override
  void initState() {
    super.initState();

    cm.setActiveToDead();

    sub = WebListeners.chatUpdate.listen((_chat) {
      final update = _chat.getTitle() != chat.title || _chat.participants.length != chat.participants.length;
      chat = _chat.merge(chat);
      if (update) {
        setState(() {});
      }
    });

  }

  @override
  void dispose() {
    sub.cancel();
    if (cm.activeChat != null) {
      cm.setActiveToAlive();
      cvc(cm.activeChat!.chat).lastFocusedNode.requestFocus();
    }
    super.dispose();
  }

  void fetchAttachments() {
    return;
  }

  void fetchLinks() {
    final query = (Database.messages.query(Message_.dateDeleted.isNull()
      & Message_.dbPayloadData.notNull()
      & Message_.balloonBundleId.contains("URLBalloonProvider"))
      ..link(Message_.chat, Chat_.id.equals(chat.id!))
      ..order(Message_.dateCreated, flags: Order.descending))
        .build();
    query.limit = 20;
    links = query.find();
    query.close();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        systemNavigationBarColor: ss.settings.immersiveMode.value ? Colors.transparent : context.theme.colorScheme.background, // navigation bar color
        systemNavigationBarIconBrightness: context.theme.colorScheme.brightness.opposite,
        statusBarColor: Colors.transparent, // status bar color
        statusBarIconBrightness: context.theme.colorScheme.brightness.opposite,
      ),
      child: Theme(
        data: context.theme.copyWith(
          // in case some components still use legacy theming
          primaryColor: context.theme.colorScheme.bubble(context, chat.isIMessage),
          colorScheme: context.theme.colorScheme.copyWith(
            primary: context.theme.colorScheme.bubble(context, chat.isIMessage),
            onPrimary: context.theme.colorScheme.onBubble(context, chat.isIMessage),
            surface: ss.settings.monetTheming.value == Monet.full
                ? null
                : (context.theme.extensions[BubbleColors] as BubbleColors?)?.receivedBubbleColor,
            onSurface: ss.settings.monetTheming.value == Monet.full
                ? null
                : (context.theme.extensions[BubbleColors] as BubbleColors?)?.onReceivedBubbleColor,
          ),
        ),
        child: Obx(() => SettingsScaffold(
          headerColor: headerColor,
          title: "Details",
          tileColor: tileColor,
          initialHeader: null,
          iosSubtitle: iosSubtitle,
          materialSubtitle: materialSubtitle,
          actions: [
            Obx(() {
              if (selected.isNotEmpty) {
                return IconButton(
                  icon: Icon(iOS ? CupertinoIcons.xmark : Icons.close, color: context.theme.colorScheme.onBackground),
                  onPressed: () {
                    selected.clear();
                  },
                );
              } else {
                return const SizedBox.shrink();
              }
            }),
            Obx(() {
              if (selected.isNotEmpty) {
                return IconButton(
                  icon: Icon(iOS ? CupertinoIcons.cloud_download : Icons.file_download, color: context.theme.colorScheme.onBackground),
                  onPressed: () {
                    final attachments = media.where((e) => selected.contains(e.guid!));
                    for (Attachment a in attachments) {
                      final file = as.getContent(a, autoDownload: false);
                      if (file is PlatformFile) {
                        as.saveToDisk(file);
                      }
                    }
                  },
                );
              } else {
                return const SizedBox.shrink();
              }
            }),
          ],
          bodySlivers: [
            SliverToBoxAdapter(
              child: ChatInfo(chat: chat),
            ),
            if (chat.isGroup)
              SliverList(
                delegate: SliverChildBuilderDelegate((context, index) {
                  final addMember = ListTile(
                    mouseCursor: MouseCursor.defer,
                    title: Text("Add ${iOS ? "Member" : "people"}", style: context.theme.textTheme.bodyLarge!.copyWith(color: context.theme.colorScheme.primary)),
                    leading: Container(
                      width: 40 * ss.settings.avatarScale.value,
                      height: 40 * ss.settings.avatarScale.value,
                      decoration: BoxDecoration(
                        color: !iOS ? null : context.theme.colorScheme.properSurface,
                        shape: BoxShape.circle,
                        border: iOS ? null : Border.all(color: context.theme.colorScheme.primary, width: 3)
                      ),
                      child: Icon(
                        Icons.add,
                        color: context.theme.colorScheme.primary,
                        size: 20
                      ),
                    ),
                    onTap: () {
                      showAddParticipant(context, chat);
                    },
                  );

                  if (index > clippedParticipants.length) {
                    if (ss.settings.enablePrivateAPI.value && chat.isIMessage && chat.isGroup && shouldShowMore) {
                      return addMember;
                    } else {
                      return const SizedBox.shrink();
                    }
                  }
                  if (index == clippedParticipants.length) {
                    if (shouldShowMore) {
                      return ListTile(
                        mouseCursor: SystemMouseCursors.click,
                        onTap: () {
                          setState(() {
                            showMoreParticipants = !showMoreParticipants;
                          });
                        },
                        title: Text(
                          showMoreParticipants ? "Show less" : "Show more",
                          style: context.theme.textTheme.bodyLarge!.copyWith(color: context.theme.colorScheme.primary),
                        ),
                        leading: Container(
                          width: 40 * ss.settings.avatarScale.value,
                          height: 40 * ss.settings.avatarScale.value,
                          decoration: BoxDecoration(
                              color: !iOS ? null : context.theme.colorScheme.properSurface,
                              shape: BoxShape.circle,
                              border: iOS ? null : Border.all(color: context.theme.colorScheme.primary, width: 3)
                          ),
                          child: Icon(
                            Icons.more_horiz,
                            color: context.theme.colorScheme.primary,
                            size: 20
                          ),
                        ),
                      );
                    } else if (ss.settings.enablePrivateAPI.value && chat.isIMessage && chat.isGroup) {
                      return addMember;
                    } else {
                      return const SizedBox.shrink();
                    }
                  }

                  return ContactTile(
                    key: Key(chat.participants[index].address),
                    handle: chat.participants[index],
                    chat: chat,
                    canBeRemoved: chat.isGroup
                        && ss.settings.enablePrivateAPI.value
                        && chat.isIMessage,
                  );
                }, childCount: clippedParticipants.length + 2),
              ),
            if (chat.participants.length > 2 && ss.settings.enablePrivateAPI.value && ss.serverDetailsSync().item4 >= 226)
              SliverToBoxAdapter(
                child: Builder(
                  builder: (context) {
                    return ListTile(
                      mouseCursor: MouseCursor.defer,
                      title: Text("Leave ${iOS ? "Chat" : "chat"}", style: context.theme.textTheme.bodyLarge!.copyWith(color: context.theme.colorScheme.error)),
                      leading: Container(
                        width: 40 * ss.settings.avatarScale.value,
                        height: 40 * ss.settings.avatarScale.value,
                        decoration: BoxDecoration(
                          color: !iOS ? null : context.theme.colorScheme.properSurface,
                          shape: BoxShape.circle,
                          border: iOS ? null : Border.all(color: context.theme.colorScheme.error, width: 3)
                        ),
                        child: Icon(
                          Icons.error_outline,
                          color: context.theme.colorScheme.error,
                          size: 20
                        ),
                      ),
                      onTap: () async {
                        showDialog(
                          context: context,
                          builder: (BuildContext context) {
                            return AlertDialog(
                              backgroundColor: context.theme.colorScheme.properSurface,
                              title: Text(
                                "Leaving chat...",
                                style: context.theme.textTheme.titleLarge,
                              ),
                              content: Container(
                                height: 70,
                                child: Center(
                                  child: CircularProgressIndicator(
                                    backgroundColor: context.theme.colorScheme.properSurface,
                                    valueColor: AlwaysStoppedAnimation<Color>(context.theme.colorScheme.primary),
                                  ),
                                ),
                              ),
                            );
                          }
                        );
                        final response = await http.leaveChat(chat.guid);
                        if (response.statusCode == 200) {
                          Navigator.of(context, rootNavigator: true).pop();
                          showSnackbar("Notice", "Left chat successfully!");
                        } else {
                          Navigator.of(context, rootNavigator: true).pop();
                          showSnackbar("Error", "Failed to leave chat!");
                        }
                      },
                    );
                  }
                ),
              ),
            const SliverPadding(
              padding: EdgeInsets.symmetric(vertical: 10),
            ),
            ChatOptions(chat: chat),
            const SliverPadding(
              padding: EdgeInsets.only(top: 50),
            ),
          ],
        ))
      ),
    );
  }
}
