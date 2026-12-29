import 'package:bluebubbles/app/layouts/conversation_list/pages/conversation_list.dart';
import 'package:bluebubbles/app/wrappers/stateful_boilerplate.dart';
import 'package:bluebubbles/app/wrappers/theme_switcher.dart';
import 'package:bluebubbles/services/services.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:get/get.dart';

class ConversationListFAB extends CustomStateful<ConversationListController> {
  const ConversationListFAB({Key? key, required super.parentController});

  @override
  State<StatefulWidget> createState() => _ConversationListFABState();
}

class _ConversationListFABState extends CustomState<ConversationListFAB, void, ConversationListController> {

  @override
  void initState() {
    super.initState();

    controller.materialScrollController.addListener(() {
      if (!material) return;
      if (controller.materialScrollStartPosition - controller.materialScrollController.offset < -75
          && controller.materialScrollController.position.userScrollDirection == ScrollDirection.reverse
          && controller.showMaterialFABText) {
        setState(() {
          controller.showMaterialFABText = false;
        });
      } else if (controller.materialScrollStartPosition - controller.materialScrollController.offset > 75
          && controller.materialScrollController.position.userScrollDirection == ScrollDirection.forward
          && !controller.showMaterialFABText) {
        setState(() {
          controller.showMaterialFABText = true;
        });
      }
    });
    ns.listener.stream.listen((event) {
      if (!mounted) return;
      if (ns.isAvatarOnly(context) && controller.showMaterialFABText) {
        setState(() {
          controller.showMaterialFABText = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final widget = Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        InkWell(
          child: FloatingActionButton(
            backgroundColor: context.theme.colorScheme.primary,
            child: Icon(
              iOS ? CupertinoIcons.pencil : Icons.message,
              color: context.theme.colorScheme.onPrimary,
              size: 25
            ),
            onPressed: () => controller.openNewChatCreator(context)
          ),
        ),
      ],
    );

    return ThemeSwitcher(
      iOSSkin: widget,
      materialSkin: AnimatedCrossFade(
        crossFadeState: controller.selectedChats.isEmpty
            ? CrossFadeState.showFirst : CrossFadeState.showSecond,
        alignment: Alignment.center,
        duration: const Duration(milliseconds: 300),
        secondChild: const SizedBox.shrink(),
        firstChild: SizedBox(
          width: ns.width(context),
          height: 125,
          child: Stack(
            alignment: Alignment.bottomCenter,
            clipBehavior: Clip.none,
            children: [
              AnimatedOpacity(
                opacity: !controller.showMaterialFABText ? 1 : 0,
                duration: const Duration(milliseconds: 300),
                child: FloatingActionButton.small(
                  heroTag: null,
                  onPressed: () async {
                    await controller.materialScrollController.animateTo(0, duration: const Duration(milliseconds: 300), curve: Curves.easeOut);
                    setState(() {
                      controller.showMaterialFABText = true;
                    });
                  },
                  child: Icon(
                    Icons.arrow_upward,
                    color: context.theme.colorScheme.onSecondary,
                  ),
                  backgroundColor: context.theme.colorScheme.secondary,
                ),
              ),
              Positioned(
                right: material ? 15 : 0,
                child: InkWell(
                  child: Container(
                    height: 65,
                    padding: const EdgeInsets.only(right: 4.5, bottom: 9),
                    child: FloatingActionButton(
                      backgroundColor: context.theme.colorScheme.primaryContainer,
                      shape: const CircleBorder(),
                      child: Padding(
                        padding: const EdgeInsets.only(left: 5.0, right: 5.0, top: 2),
                        child: Icon(
                          CupertinoIcons.bubble_left,
                          color: context.theme.colorScheme.onPrimaryContainer,
                          size: 24,
                        ),
                      ),
                      onPressed: () => controller.openNewChatCreator(context),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      samsungSkin: widget,
    );
  }
}
