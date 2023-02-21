import 'package:flutter/material.dart';
import 'package:things/theme/custom_theme.dart';
import 'package:things/custom_widgets/buttons/switch_button.dart';
import 'package:things/widgets/gap.dart';
import 'package:things/widgets/title_of_card.dart';

class DurationPicker extends StatefulWidget {
  static int get minutesInADay => 1440 /*Minutes in a day*/ - 5 /*Safety threshold*/;

  static List<int> minDurations = [0, 5, 30, 90];
  static List<int> maxDurations = [5, 30, 90, minutesInADay];

  Duration initialValueMin, initialValueMax;
  Function(Duration minDuration, Duration maxDuration) onUpdate;

  DurationPicker({Key? key, required this.initialValueMin, required this.initialValueMax, required this.onUpdate}) : super(key: key);

  @override
  State<DurationPicker> createState() => _DurationPickerState();
}

class _DurationPickerState extends State<DurationPicker> {
  late Duration stateMinDur, stateMaxDur;

  @override
  void initState() {
    stateMinDur = widget.initialValueMin;
    stateMaxDur = widget.initialValueMax;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    //print ("Building duration configuration");

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            SwitchButton(
                child: const Text("< 5 min."),
                onUpdate: (value) => setNewDuration(
                      min: DurationPicker.minDurations[0], // 0
                      max: DurationPicker.maxDurations[0], // 5
                    ),
                selected: isInBetween(DurationPicker.minDurations[0], DurationPicker.maxDurations[0])),
            SwitchButton(
                child: const Text("< 30 min."),
                onUpdate: (value) => setNewDuration(
                      min: DurationPicker.minDurations[1], // 5
                      max: DurationPicker.maxDurations[1], // 30
                    ),
                selected: isInBetween(DurationPicker.minDurations[1], DurationPicker.maxDurations[1])),
          ],
        ),
        const Gap.vertical(),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            SwitchButton(
                child: const Text("< 1:30 hrs."),
                onUpdate: (value) => setNewDuration(
                      min: DurationPicker.minDurations[2], // 30
                      max: DurationPicker.maxDurations[2], // 90
                    ),
                selected: isInBetween(DurationPicker.minDurations[2], DurationPicker.maxDurations[2])),
            SwitchButton(
                child: const Text("> 1:30hrs."),
                onUpdate: (value) => setNewDuration(
                      min: DurationPicker.minDurations[3], // 90
                      max: DurationPicker.maxDurations[3], // MAX
                    ),
                selected: isInBetween(DurationPicker.minDurations[3], DurationPicker.maxDurations[3])),
          ],
        )
      ],
    );
  }

  void setNewDuration({required int min, required int max}) {
    print("NEW DURATION Set in duration configuration: $min and $max");

    Duration minDuration = Duration(minutes: min);

    Duration maxDuration = Duration(minutes: max);

    setState(() {
      stateMinDur = minDuration;
      stateMaxDur = maxDuration;
      widget.onUpdate(minDuration, maxDuration);
    });
  }

  bool isInBetween(int min, int max) {
    //print("~~~~~~~~ Evaluating in between $min and $max from... $stateMinDur and $stateMaxDur");

    int initialMin = stateMinDur.inMinutes;
    int initialMax = stateMaxDur.inMinutes;
    double average = (initialMax + initialMin) / 2.0;
    bool result = min <= average && average <= max;

    //print ("Evaluation result = $result");
    return result;
  }
}
