import 'package:flutter/material.dart';
import 'package:things/custom_widgets/buttons/switch_button.dart';
import 'package:things/l10n/wrapper.dart';
import 'package:things/utils/debug.dart';
import 'package:things/widgets/gap.dart';
import 'package:things/widgets/shimmer.dart';

class DurationPicker extends StatefulWidget {
  static int get minutesInADay => 1440 /*Minutes in a day*/ - 5 /*Safety threshold*/;

  static List<int> minDurations = [0, 5, 30, 90];
  static List<int> maxDurations = [5, 30, 90, minutesInADay];

  final Duration? initialValueMin, initialValueMax;
  final Function(Duration minDuration, Duration maxDuration) onUpdate;

  const DurationPicker({Key? key, required this.initialValueMin, required this.initialValueMax, required this.onUpdate}) : super(key: key);

  @override
  State<DurationPicker> createState() => _DurationPickerState();
}

class _DurationPickerState extends State<DurationPicker> {
  late Duration stateMinDur, stateMaxDur;

  bool get validInitialValues => widget.initialValueMin != null && widget.initialValueMax != null;

  @override
  void initState() {
    stateMinDur = widget.initialValueMin ?? /* Placeholder */ const Duration();
    stateMaxDur = widget.initialValueMax ?? /* Placeholder */ const Duration();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    //print ("Building duration configuration");

    return ShimmerEffect(
      enabled: false,//!validInitialValues, // TODO: CHeck why the shimmer effect appears to be so light
      fill: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              SwitchButton(
                  onUpdate: !validInitialValues? null : (value) => setNewDuration(
                        min: DurationPicker.minDurations[0], // 0
                        max: DurationPicker.maxDurations[0], // 5
                      ),
                  selected: validInitialValues && isInBetween(DurationPicker.minDurations[0], DurationPicker.maxDurations[0]),
                  child: Text("< 5 ${localizedText(context).minuteShort(5)}.")),
              SwitchButton(
                  onUpdate: !validInitialValues? null : (value) => setNewDuration(
                        min: DurationPicker.minDurations[1], // 5
                        max: DurationPicker.maxDurations[1], // 30
                      ),
                  selected: validInitialValues && isInBetween(DurationPicker.minDurations[1], DurationPicker.maxDurations[1]),
                  child: Text("< 30 ${localizedText(context).minuteShort(30)}.")),
            ],
          ),
          const Gap.vertical(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              SwitchButton(
                  onUpdate: !validInitialValues? null : (value) => setNewDuration(
                        min: DurationPicker.minDurations[2], // 30
                        max: DurationPicker.maxDurations[2], // 90
                      ),
                  selected: validInitialValues && isInBetween(DurationPicker.minDurations[2], DurationPicker.maxDurations[2]),
                  child: Text("< 1:30 ${localizedText(context).hoursShort(1.5)}.")),
              SwitchButton(
                  onUpdate: !validInitialValues? null : (value) => setNewDuration(
                        min: DurationPicker.minDurations[3], // 90
                        max: DurationPicker.maxDurations[3], // MAX
                      ),
                  selected: validInitialValues && isInBetween(DurationPicker.minDurations[3], DurationPicker.maxDurations[3]),
                  child: Text("> 1:30 ${localizedText(context).minuteShort(1.5)}.")),
            ],
          )
        ],
      ),
    );
  }

  void setNewDuration({required int min, required int max}) {
    if (!validInitialValues) return;

    Debug.logDev("NEW DURATION Set in duration configuration: $min and $max");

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
