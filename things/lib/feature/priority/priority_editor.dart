import "package:flutter/material.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/flutter_essentials/library.dart";

class PriorityEditor extends StatefulWidget {
  final double? initialValue;
  final void Function(double newValue) onUpdate;

  const PriorityEditor({Key? key, required this.initialValue, required this.onUpdate}) : super(key: key);

  @override
  State<PriorityEditor> createState() => _PriorityEditorState();
}

class _PriorityEditorState extends State<PriorityEditor> {
  late double priority;

  String get labelOfCurrentPriority {
    if (priority < 1 / 3) {
      return localizedText(context).ifPossible;
    } else if (priority <= 1 - 1 / 3) {
      return localizedText(context).itMustBeDone;
    } else {
      return localizedText(context).asSoonAsPossible;
    }
  }

  @override
  void initState() {
    priority = widget.initialValue ?? /* Placeholder */ 0;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return ShimmerEffect(
      enabled: widget.initialValue == null,
      child: Slider(
        value: priority,
        onChanged: (double value) {
          setState(() {
            priority = value;
            widget.onUpdate(value);
          });
        },
        label: labelOfCurrentPriority,
        min: 0.0,
        max: 1.0,
        divisions: 2,
      ),
    );
  }
}
