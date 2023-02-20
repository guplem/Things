import 'package:flutter/material.dart';
import 'package:things/poy/utils/flutter_shortcuts.dart';
import 'package:things/poy/theme/custom_theme.dart';
import 'package:things/feature/duration/duration_picker.dart';
import 'package:things/widgets/title_of_card.dart';

class DurationSelector extends StatefulWidget {
  Duration? initialMinDuration;
  Duration initialMaxDuration;
  Function(Duration newMin, Duration newMax) onSave;
  String title;

  // TODO: Not in use(?) Delete(?)
  DurationSelector({Key? key, required this.initialMinDuration, required this.initialMaxDuration, required this.onSave, required this.title}) : super(key: key);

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
        padding: CustomTheme.paddingInnerCard,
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
                print("NEW DURATION Set in duration configuration: $min and $max");
                durationMin = min;
                durationMax = max;
              }),
            ),
            Row(
              children: [
                const Spacer(),
                Padding(
                  padding: CustomTheme.paddingHorizontal,
                  child: ElevatedButton(
                      child: const Text("Save"),
                      onPressed: () {
                        // widget.onSave(DateTime.fromMillisecondsSinceEpoch(durationMin!.inMilliseconds), DateTime.fromMillisecondsSinceEpoch(durationMax.inMilliseconds));
                        widget.onSave(durationMin, durationMax);
                        FlutterShortcuts.pop(context);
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
