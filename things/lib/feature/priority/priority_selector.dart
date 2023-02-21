import 'package:flutter/material.dart';
import 'package:things/theme/custom_theme.dart';
import 'package:things/feature/priority/priority_slider.dart';
import 'package:things/widgets/gap.dart';
import 'package:things/widgets/title_of_card.dart';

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
        padding: CustomTheme.paddingInnerCard,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            const TitleOfCard(title: "Set a priority for the Thing"),
            PrioritySlider(initialValue: widget.initialValue, onUpdate: (newValue) => setState(() => selectedPriority = newValue)),
            const Gap.verticalNewSection(),
            ElevatedButton(
                child: const Text("Save"),
                onPressed: () {
                  widget.onSave(selectedPriority);
                }),
          ],
        ),
      ),
    );
  }

}
