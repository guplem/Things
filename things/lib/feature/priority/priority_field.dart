import 'package:flutter/material.dart';
import 'package:things/custom_widgets/library.dart';
import 'package:things/l10n/wrapper.dart';
import 'package:things/theme/theme.dart';
import 'package:things/feature/priority/priority_slider.dart';
import 'package:things/flutter_essentials/library.dart';

class PriorityField extends StatelessWidget {
  const PriorityField({Key? key, required this.initialValue, required this.onUpdate}) : super(key: key);
  final Function(double newValue) onUpdate;
  final double? initialValue;
  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      color: ThemeCustom.colorScheme(context).surface,
      child: Padding(
        padding: ThemeCustom.paddingInnerCard,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TitleOfCard(title: localizedText(context).priority(1)),
            PrioritySlider(initialValue: initialValue, onUpdate: (val) => onUpdate(val)),
          ],
        ),
      ),
    );
  }
}
