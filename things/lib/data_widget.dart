import "package:flutter/material.dart";
import "package:things/custom_widgets/texts/title_of_card.dart";
import "package:things/feature/rejection/rejection_reason.dart";
import "package:things/flutter_essentials/library.dart";

abstract class DataWidget extends StatefulWidget {
  final Function onUpdate;

  const DataWidget({Key? key, required this.onUpdate}) : super(key: key);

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
