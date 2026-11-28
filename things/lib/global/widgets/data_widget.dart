// ignore_for_file: unused_import

import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/global/widgets/texts/title_of_card.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/module/rejection/rejection_icon.dart";
import "package:things/module/rejection/rejection_reason.dart";
import "package:things/router/app_router.dart";
import "package:things/theme/app_icons.dart";
import "package:things/theme/theme_custom.dart";

/// The first type parameter is the type of the initial value.
/// The second type parameter is the type of the updated value.
abstract class DataWidget<I, U> extends StatefulWidget {
  final I initialValue;
  final Function(U newValue) onUpdate;

  const DataWidget({super.key, required this.onUpdate, required this.initialValue});

  static void inPopup(
    BuildContext context, {
    required String? title,
    Widget? footer,
    required Widget Function(BuildContext) editor,
    String? closeButtonText,
    List<Widget>? additionalActions,
  }) {
    showDialog(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: title != null ? Text(title) : null,
        content: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height, maxWidth: MediaQuery.of(context).size.width),
          child: Column(spacing: ThemeCustom.spaceVertical, mainAxisSize: MainAxisSize.min, children: [editor(context), ?footer]),
        ),
        actions: [
          ...?additionalActions,
          TextButton(onPressed: () => AppRouter().maybePop(), child: Text(closeButtonText ?? localizedText(context).okay)),
        ],
      ),
    );
  }

  static Widget inRejection(
    BuildContext context, {
    required DataWidget editor,
    required RejectionIcon icon,
    String? explanation,
    required String title,
    String? selectedText,
  }) {
    return RejectionReason(icon: icon, title: title, explanation: explanation ?? "", selectedText: selectedText, child: editor);
  }

  static Widget inCard({required String? title, required DataWidget editor, String? helpMessage, bool center = false}) {
    return AreaCard(
      child: Padding(
        padding: ThemeCustom.paddingInnerCard,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            if (title != null)
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  TitleOfCard(title: title, padding: false),
                  if (helpMessage != null)
                    Tooltip(
                      triggerMode: TooltipTriggerMode.tap,
                      message: helpMessage,
                      child: const Padding(
                        padding: EdgeInsets.only(bottom: 5, left: ThemeCustom.spaceHorizontal),
                        child: Icon(AppIcons.info, size: 18),
                      ),
                    ),
                ],
              ),
            center ? Center(child: editor) : editor,
          ],
        ),
      ),
    );
  }
}
