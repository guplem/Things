import 'package:flutter/material.dart';
import 'package:things/poy/theme/custom_theme.dart';
import 'package:things/feature/priority/priority_slider.dart';
import 'package:things/feature/priority/priority_selector.dart';
import 'package:things/widgets/title_of_card.dart';

class PriorityField extends StatelessWidget {
  PriorityField({Key? key, required this.initialValue, required this.onUpdate}) : super(key: key);
  Function(double newValue) onUpdate;
  final double initialValue;
  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      color: Theme.of(context).colorScheme.surfaceVariant,
      child: Padding(
        padding: CustomTheme.paddingInnerCard,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const TitleOfCard(title: "Priority"),
            PrioritySlider(initialValue: initialValue, onUpdate: (val) => onUpdate(val)),
          ],
        ),
      ),
    );
  }
}
