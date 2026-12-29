
import 'package:bluebubbles/app/layouts/conversation_view/widgets/header/header_widgets.dart';
import 'package:bluebubbles/services/services.dart';
import 'package:flutter/material.dart';

class TitleBarWrapper extends StatelessWidget {
  TitleBarWrapper({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: <Widget>[
        child,
        if (ss.settings.showConnectionIndicator.value) const ConnectionIndicator(),
      ],
    );
  }
}
