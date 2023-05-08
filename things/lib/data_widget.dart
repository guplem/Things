import "package:flutter/material.dart";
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

  static Widget displayInCard(DataWidget widget) {
    return AreaCard(child: widget);
  }
}