import "package:flutter/material.dart";
import "package:things/custom_widgets/texts/title_of_card.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";

abstract class DataWidget extends StatefulWidget {
  final Function onUpdate;

  const DataWidget({Key? key, required this.onUpdate}) : super(key: key);

  static void displayAsAlertDialog(BuildContext context, DataWidget widget) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          content: widget,
        );
      },
    );
  }

  static Widget displayInCard(BuildContext context, DataWidget widget) {
    return AreaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TitleOfCard(title: localizedText(context).duration),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [widget],
          ),
        ],
      ),
    );
  }
}
