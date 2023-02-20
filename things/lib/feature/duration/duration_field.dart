import 'package:flutter/material.dart';
import 'package:things/poy/theme/custom_theme.dart';
import 'package:things/feature/priority/priority_slider.dart';
import 'package:things/feature/priority/priority_selector.dart';
import 'package:things/widgets/title_of_card.dart';

import 'duration_picker.dart';

class DurationField extends StatelessWidget {
  DurationField({Key? key, required this.initialValueMin, required this.initialValueMax, required this.onUpdate}) : super(key: key);
  Function(Duration min, Duration max) onUpdate;
  final Duration initialValueMin, initialValueMax;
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
            const TitleOfCard(title: "Duration"),
            DurationPicker(onUpdate: (min, max) => onUpdate(min, max), initialValueMin: initialValueMin, initialValueMax: initialValueMax,),
          ],
        ),
      ),
    );
  }
}
