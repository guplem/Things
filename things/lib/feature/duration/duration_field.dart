import 'package:flutter/material.dart';
import 'package:things/custom_widgets/library.dart';
import 'package:things/l10n/wrapper.dart';
import 'package:things/theme/theme.dart';
import 'package:things/flutter_essentials/library.dart';
import 'duration_picker.dart';

class DurationField extends StatelessWidget {
  const DurationField({Key? key, required this.initialValueMin, required this.initialValueMax, required this.onUpdate}) : super(key: key);
  final Function(Duration min, Duration max) onUpdate;
  final Duration? initialValueMin, initialValueMax;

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
            TitleOfCard(title: localizedText(context).duration),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                DurationPicker(onUpdate: (min, max) => onUpdate(min, max), initialValueMin: initialValueMin, initialValueMax: initialValueMax),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
