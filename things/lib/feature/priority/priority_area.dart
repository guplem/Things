import "package:flutter/material.dart";
import "package:things/custom_widgets/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/feature/priority/priority_editor.dart";
import "package:things/flutter_essentials/library.dart";

class PriorityArea extends StatelessWidget {
  const PriorityArea({Key? key, required this.initialValue, required this.onUpdate}) : super(key: key);
  final void Function(double newValue) onUpdate;
  final double? initialValue;
  @override
  Widget build(BuildContext context) {
    return AreaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TitleOfCard(title: localizedText(context).priority(1)),
          PriorityEditor(initialValue: initialValue, onUpdate: (val) => onUpdate(val)),
        ],
      ),
    );
  }
}
