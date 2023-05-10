import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "package:things/custom_widgets/texts/title_of_card.dart";
import "package:things/feature/rejection/rejection_reason.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";

abstract class DataWidget extends StatefulWidget {
  final Function onUpdate;
  final dynamic initialValue;

  const DataWidget({Key? key, required this.onUpdate, required this.initialValue}) : super(key: key);

  static void inPopup(BuildContext context, {required String? title, required DataWidget searcher}) {
    showDialog(
      context: context,
      builder: (BuildContext context) => AlertDialog(
        title: title != null ? Text(title) : null,
        content: searcher,
        actions: [TextButton(onPressed: () => context.router.pop(), child: Text(localizedText(context).close))],
      ),
    );
  }

  static Widget inRejection(BuildContext context, {required DataWidget editor, required Image image, String? explanation, required String title, String? selectedText}) {
    return RejectionReason(
      image: image,
      title: title,
      explanation: explanation ?? "",
      selectedText: selectedText,
      child: editor,
    );
  }

  static Widget inCard({required String? title, required DataWidget editor}) {
    return AreaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null) TitleOfCard(title: title),
          Center(child: editor),
        ],
      ),
    );
  }
}
