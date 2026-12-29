import 'package:bluebubbles/utils/logger/logger.dart';
import 'package:bluebubbles/app/components/avatars/contact_avatar_widget.dart';
import 'package:bluebubbles/database/models.dart';
import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart' hide Response;
import 'package:bluebubbles/helpers/helpers.dart';
import 'package:bluebubbles/services/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_slidable/flutter_slidable.dart';

class ContactTile extends StatelessWidget {
  final Handle handle;
  final Chat chat;
  final bool canBeRemoved;

  Contact? get contact => handle.contact;

  ContactTile({
    super.key,
    required this.handle,
    required this.chat,
    required this.canBeRemoved,
  });

  @override
  Widget build(BuildContext context) {
    final bool redactedMode = ss.settings.redactedMode.value;
    final bool hideInfo = redactedMode && ss.settings.hideContactInfo.value;
    final child = InkWell(
      onLongPress: () {
        Clipboard.setData(ClipboardData(text: handle.address));
        showSnackbar("Copied", "Address copied to clipboard!");
      },
      child: ListTile(
        mouseCursor: MouseCursor.defer,
        title: RichText(
          text: TextSpan(
            children: MessageHelper.buildEmojiText(
                handle.displayName,
                context.theme.textTheme.bodyLarge!
            ),
          ),
        ),
        subtitle: contact == null || hideInfo ? null : Text(
          handle.formattedAddress ?? handle.address,
          style: context.theme.textTheme.bodyMedium!.copyWith(color: context.theme.colorScheme.outline),
        ),
        leading: ContactAvatarWidget(
          key: Key("${handle.address}-contact-tile"),
          handle: handle,
          borderThickness: 0.1,
        ),
        trailing: Container(width: 2),
      ),
    );

    return canBeRemoved ? Slidable(
      endActionPane: ActionPane(
        motion: const StretchMotion(),
        extentRatio: 0.25,
        children: [
          SlidableAction(
            label: 'Remove',
            backgroundColor: Colors.red,
            icon: ss.settings.skin.value == Skins.iOS ? CupertinoIcons.trash : Icons.delete_outlined,
            onPressed: (_) async {
              showDialog(
                context: context,
                builder: (BuildContext context) {
                  return AlertDialog(
                    backgroundColor: context.theme.colorScheme.properSurface,
                    title: Text(
                      "Removing participant...",
                      style: context.theme.textTheme.titleLarge,
                    ),
                    content: Container(
                      height: 70,
                      child: Center(child: buildProgressIndicator(context)),
                    ),
                  );
                }
              );

              http.chatParticipant("remove", chat.guid, handle.address).then((response) async {
                Navigator.of(context, rootNavigator: true).pop();
                Logger.info("Removed participant ${handle.address}");
                showSnackbar("Notice", "Removed participant from chat!");
              }).catchError((err, stack) {
                Logger.error("Failed to remove participant ${handle.address}", error: err, trace: stack);
                late final String error;
                if (err is Response) {
                  error = err.data["error"]["message"].toString();
                } else {
                  error = err.toString();
                }
                showSnackbar("Error", "Failed to remove participant: $error");
              });
            },
          ),
        ],
      ),
      child: child,
    ) : child;
  }
}
