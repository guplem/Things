import "package:flutter/material.dart";
import "package:things/custom_widgets/data_widget.dart";
import "package:things/feature/importance/importance_helper.dart";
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
  late double importance;

  @override
  void initState() {
    importance = widget.initialValue ?? /* Placeholder */ 0;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return ShimmerEffect(
      enabled: widget.initialValue == null,
      child: Column(
        // crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(importance.toString()),
          Slider(
            value: importance,
            activeColor: isExpectedImportanceValue(importance) ? null : Theme.of(context).colorScheme.error,
            onChanged: (double value) {
              setState(() {
                importance = value;
                widget.onUpdate(value);
              });
            },
            label: getImportanceLabel(context, importance, feminine: true),
            min: 0.0,
            max: 1.0,
            divisions: 3,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(getImportanceIcon(importance)),
              const Gap.horizontal(),
              Flexible(child: Text(getImportanceExplanation(context, importance))),
            ],
          ),
        ],
      ),
    );
  }
}
