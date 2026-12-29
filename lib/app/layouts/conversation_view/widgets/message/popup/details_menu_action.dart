
import 'package:bluebubbles/helpers/helpers.dart';
import 'package:bluebubbles/services/backend/settings/settings_service.dart';
import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// When adding a new [DetailsMenuAction], make sure to add corresponding entries to
/// the [_actionToIcon] and [_actionToText] Maps
enum DetailsMenuAction {
  Reply,
  Save,
  OpenInNewTab,
  CopyText,
  SaveOriginal,
  SaveLivePhoto,
  OpenDirectMessage,
  ViewThread,
  ReDownloadFromServer,
  UndoSend,
  Edit,
  Forward,
  StartConversation,
  CopySelection,
  Delete,
  Bookmark,
  SelectMultiple,
  MessageInfo,
}

const Map<DetailsMenuAction, (IconData, IconData)> _actionToIcon = {
  DetailsMenuAction.Reply: (CupertinoIcons.reply, Icons.reply),
  DetailsMenuAction.Save: (CupertinoIcons.cloud_download, Icons.file_download),
  DetailsMenuAction.OpenInNewTab: (CupertinoIcons.macwindow, Icons.open_in_browser),
  DetailsMenuAction.CopyText: (CupertinoIcons.doc_on_clipboard, Icons.content_copy),
  DetailsMenuAction.SaveOriginal: (CupertinoIcons.cloud_download, Icons.file_download),
  DetailsMenuAction.SaveLivePhoto: (CupertinoIcons.photo, Icons.motion_photos_on_outlined),
  DetailsMenuAction.OpenDirectMessage: (CupertinoIcons.arrow_up_right_square, Icons.open_in_new),
  DetailsMenuAction.ViewThread: (CupertinoIcons.bubble_left_bubble_right, Icons.forum),
  DetailsMenuAction.ReDownloadFromServer: (CupertinoIcons.refresh, Icons.refresh),
  DetailsMenuAction.UndoSend: (CupertinoIcons.arrow_uturn_left, Icons.undo),
  DetailsMenuAction.Edit: (CupertinoIcons.pencil, Icons.edit_outlined),
  DetailsMenuAction.Forward: (CupertinoIcons.arrow_right, Icons.forward),
  DetailsMenuAction.StartConversation: (CupertinoIcons.chat_bubble, Icons.message),
  DetailsMenuAction.CopySelection: (CupertinoIcons.text_cursor, Icons.content_copy),
  DetailsMenuAction.Delete: (CupertinoIcons.trash, Icons.delete_outlined),
  DetailsMenuAction.Bookmark: (CupertinoIcons.bookmark, Icons.bookmark_outlined),
  DetailsMenuAction.SelectMultiple: (CupertinoIcons.checkmark_square, Icons.check_box_outlined),
  DetailsMenuAction.MessageInfo: (CupertinoIcons.info, Icons.info),
};

const Map<DetailsMenuAction, String> _actionToText = {
  DetailsMenuAction.Reply: "Reply",
  DetailsMenuAction.Save: "Save",
  DetailsMenuAction.OpenInNewTab: "Open In New Tab",
  DetailsMenuAction.CopyText: "Copy",
  DetailsMenuAction.SaveOriginal: "Save Original",
  DetailsMenuAction.SaveLivePhoto: "Save Live Photo",
  DetailsMenuAction.OpenDirectMessage: "Open Direct Message",
  DetailsMenuAction.ViewThread: "View Thread",
  DetailsMenuAction.ReDownloadFromServer: "Re-download From Server",
  DetailsMenuAction.UndoSend: "Undo Send",
  DetailsMenuAction.Edit: "Edit",
  DetailsMenuAction.Forward: "Forward",
  DetailsMenuAction.StartConversation: "Start Conversation",
  DetailsMenuAction.CopySelection: "Copy Selection",
  DetailsMenuAction.Delete: "Delete",
  DetailsMenuAction.Bookmark: "Add/Remove Bookmark",
  DetailsMenuAction.SelectMultiple: "Select Multiple",
  DetailsMenuAction.MessageInfo: "Message Info",
};

class CustomDetailsMenuActionWidget extends StatelessWidget {
  final VoidCallback? onTap;
  final String title;
  final IconData iosIcon;
  final IconData nonIosIcon;
  final bool? shouldDisable;

  CustomDetailsMenuActionWidget({
    super.key,
    this.onTap,
    required this.title,
    required this.iosIcon,
    required this.nonIosIcon,
    this.shouldDisable,
  });

  @override
  Widget build(BuildContext context) {
    bool isDisabled = shouldDisable ?? false;
    Color color = isDisabled ? Colors.grey : context.theme.colorScheme.properOnSurface;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: isDisabled ? null : onTap,
        child: ListTile(
          mouseCursor: SystemMouseCursors.click,
          dense: false,
          title: Text(
            title,
            style: context.theme.textTheme.bodyLarge!.copyWith(color: color),
          ),
          trailing: Icon(
            ss.settings.skin.value == Skins.iOS ? iosIcon : nonIosIcon,
            color: color,
          ),
        ),
      ),
    );
  }
}

class DetailsMenuActionWidget extends CustomDetailsMenuActionWidget {
  final DetailsMenuAction action;
  final String? customTitle;
  final bool? shouldDisableBtn;

  DetailsMenuActionWidget({
    super.key,
    super.onTap,
    this.customTitle,
    required this.action,
    this.shouldDisableBtn,
  }) : super(
            title: customTitle ?? _actionToText[action]!,
            iosIcon: _actionToIcon[action]!.$1,
            nonIosIcon: _actionToIcon[action]!.$2,
            shouldDisable: shouldDisableBtn);
}
