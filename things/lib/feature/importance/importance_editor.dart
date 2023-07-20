import "package:flutter/material.dart";
import "package:things/custom_widgets/data_widget.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/flutter_essentials/library.dart";

class ImportanceEditor extends DataWidget {
  const ImportanceEditor({
    Key? key,
    required double? initialValue,
    required Function(double newValue) onUpdate,
  }) : super(
          key: key,
          onUpdate: onUpdate,
          initialValue: initialValue,
        );

  @override
  State<ImportanceEditor> createState() => _ImportanceEditorState();
}

class _ImportanceEditorState extends State<ImportanceEditor> {
  late double priority;

  String get labelOfCurrentPriority {
    if (priority < 1 / 3) {
      return localizedText(context).optional(1);
    } else if (priority <= 1 - 1 / 3) {
      return localizedText(context).mandatoryFem(1);
    } else {
      return localizedText(context).criticalFem(1);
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
