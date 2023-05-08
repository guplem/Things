import "package:flutter/material.dart";
import "package:things/custom_widgets/texts/title_of_card.dart";
import "package:things/flutter_essentials/library.dart";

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

  static Widget displayInCard({required String? title, required DataWidget editor}) {
    return AreaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null) TitleOfCard(title: title),
          Center(child: editor),
          // Row(
          //   mainAxisAlignment: MainAxisAlignment.center,
          //   children: [editor],
          // ),
        ],
      ),
    );
  }
}
