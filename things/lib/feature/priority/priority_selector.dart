import 'package:flutter/material.dart';
import 'package:things/custom_widgets/library.dart';
import 'package:things/l10n/wrapper.dart';
import 'package:things/theme/theme.dart';
import 'package:things/feature/priority/priority_slider.dart';
import 'package:things/flutter_essentials/library.dart';

class PrioritySelector extends StatefulWidget {
  final double initialValue;
  final Function(double newValue) onSave;

  const PrioritySelector({Key? key, required this.initialValue, required this.onSave}) : super(key: key);

  @override
  State<PrioritySelector> createState() => _PrioritySelectorState();
}

class _PrioritySelectorState extends State<PrioritySelector> {
  late double selectedPriority;

  @override
  void initState() {
    selectedPriority = widget.initialValue;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: ThemeCustom.paddingInnerCard,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            TitleOfCard(title: localizedText(context).setAPriorityFor(localizedText(context).thing)),
            PrioritySlider(initialValue: widget.initialValue, onUpdate: (newValue) => setState(() => selectedPriority = newValue)),
            const Gap.verticalNewSection(),
            FilledButton(
                child: Text(localizedText(context).setAPriorityFor(localizedText(context).thing(1))),
                onPressed: () {
                  widget.onSave(selectedPriority);
                }),
          ],
        ),
      ),
    );
  }

}
