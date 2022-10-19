import 'package:flutter/material.dart';
import 'package:things/poy/utils/flutter_shortcuts.dart';
import 'package:things/poy/theme/custom_theme.dart';
import 'package:things/widgets/duration_picker.dart';

class DurationSelector extends StatefulWidget {
  DateTime? initialMinDuration, initialMaxDuration;
  Function(DateTime? newMin, DateTime? newMax) onSave;

  // TODO: Not in use(?) Delete(?)
  DurationSelector({Key? key, this.initialMinDuration, this.initialMaxDuration, required this.onSave}) : super(key: key);

  @override
  State<DurationSelector> createState() => _DurationSelectorState();
}

class _DurationSelectorState extends State<DurationSelector> {
  late Duration? durationMin, durationMax;

  @override
  void initState() {
    durationMin = widget.initialMinDuration != null ? Duration(milliseconds: widget.initialMinDuration!.millisecondsSinceEpoch) : null;
    durationMax = widget.initialMaxDuration != null ? Duration(milliseconds: widget.initialMaxDuration!.millisecondsSinceEpoch) : null;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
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
                    widget.onSave(durationMin == null? null : DateTime.fromMillisecondsSinceEpoch(durationMin!.inMilliseconds), durationMax == null? null : DateTime.fromMillisecondsSinceEpoch(durationMax!.inMilliseconds));
                    FlutterShortcuts.pop(context);
                  }),
            ),
          ],
        ),
      ],
    );
  }
}
