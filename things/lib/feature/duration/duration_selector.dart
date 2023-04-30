import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:things/custom_widgets/library.dart';
import 'package:things/l10n/wrapper.dart';
import 'package:things/theme/theme.dart';
import 'package:things/feature/duration/duration_picker.dart';
import 'package:things/flutter_essentials/library.dart';

class DurationSelector extends StatefulWidget {
  final Duration? initialMinDuration;
  final Duration initialMaxDuration;
  final Function(Duration newMin, Duration newMax) onSave;
  final String title;

  // TODO: Not in use(?) Delete(?)
  const DurationSelector({Key? key, required this.initialMinDuration, required this.initialMaxDuration, required this.onSave, required this.title}) : super(key: key);

  @override
  State<DurationSelector> createState() => _DurationSelectorState();
}

class _DurationSelectorState extends State<DurationSelector> {
  late Duration durationMin, durationMax;

  @override
  void initState() {
    durationMin = widget.initialMinDuration ?? widget.initialMaxDuration - const Duration(minutes: 1);
    durationMax = widget.initialMaxDuration;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: ThemeCustom.paddingInnerCard,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(children: [TitleOfCard(title: widget.title), const Spacer()]),
            DurationPicker(
              initialValueMax: durationMax,
              initialValueMin: durationMin,
              onUpdate: (min, max) => setState(() {
                Debug.logDev("NEW DURATION Set in duration configuration: $min and $max");
                durationMin = min;
                durationMax = max;
              }),
            ),
            Row(
              children: [
                const Spacer(),
                Padding(
                  padding: ThemeCustom.paddingHorizontal,
                  child: FilledButton(
                      child: Text(localizedText(context).save),
                      onPressed: () {
                        // widget.onSave(DateTime.fromMillisecondsSinceEpoch(durationMin!.inMilliseconds), DateTime.fromMillisecondsSinceEpoch(durationMax.inMilliseconds));
                        widget.onSave(durationMin, durationMax);
                        context.router.pop();
                      }),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
