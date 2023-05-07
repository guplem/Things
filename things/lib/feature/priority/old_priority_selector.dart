import "package:flutter/material.dart";
import "package:things/custom_widgets/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/feature/priority/priority_editor.dart";
import "package:things/flutter_essentials/library.dart";

// TODO: Delete and start using [PriorityEditor] instead
class OldPrioritySelector extends StatefulWidget {
  final double initialValue;
  final void Function(double newValue) onSave;

  const OldPrioritySelector({Key? key, required this.initialValue, required this.onSave}) : super(key: key);

  @override
  State<OldPrioritySelector> createState() => _OldPrioritySelectorState();
}

class _OldPrioritySelectorState extends State<OldPrioritySelector> {
  late double selectedPriority;

  @override
  void initState() {
    selectedPriority = widget.initialValue;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return ElevatedCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          TitleOfCard(title: localizedText(context).setAPriorityFor(localizedText(context).thing)),
          PriorityEditor(initialValue: widget.initialValue, onUpdate: (newValue) => setState(() => selectedPriority = newValue)),
          const Gap.verticalNewSection(),
          FilledButton(
              child: Text(localizedText(context).setAPriorityFor(localizedText(context).thing(1))),
              onPressed: () {
                widget.onSave(selectedPriority);
              }),
        ],
      ),
    );
  }

}
