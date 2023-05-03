import "package:flutter/material.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/flutter_essentials/library.dart";

enum DurationOption {
  fewMinutes, // <5 min
  halfHour, // <30 min
  moreThanAnHour, // < 1:30h
  multipleHours, // > 1:30h
}

class DurationPicker extends StatefulWidget {
  static int get minutesInADay => 1440 /*Minutes in a day*/ - 5 /*Safety threshold*/;

  static List<int> minDurations = [0, 5, 30, 90];
  static List<int> maxDurations = [5, 30, 90, minutesInADay];

  final Duration? initialValueMin, initialValueMax;
  final void Function(Duration minDuration, Duration maxDuration) onUpdate;

  const DurationPicker({Key? key, required this.initialValueMin, required this.initialValueMax, required this.onUpdate}) : super(key: key);

  @override
  State<DurationPicker> createState() => _DurationPickerState();
}

class _DurationPickerState extends State<DurationPicker> {
  DurationOption? durationOptionSelected;

  bool get validInitialValues => widget.initialValueMin != null && widget.initialValueMax != null;

  @override
  Widget build(BuildContext context) {
    if (validInitialValues && durationOptionSelected == null) {
      Duration minDur = widget.initialValueMin!;
      Duration maxDur = widget.initialValueMax!;

      Debug.logDev("Initial values of the duration = $minDur - $maxDur");

      double avgInitialDur = (minDur.inMinutes + maxDur.inMinutes) / 2.0;

      if (DurationPicker.minDurations[0] <= avgInitialDur && avgInitialDur <= DurationPicker.maxDurations[0]) {
        durationOptionSelected = DurationOption.fewMinutes;
      } else if (DurationPicker.minDurations[1] <= avgInitialDur && avgInitialDur <= DurationPicker.maxDurations[1]) {
        durationOptionSelected = DurationOption.halfHour;
      } else if (DurationPicker.minDurations[2] <= avgInitialDur && avgInitialDur <= DurationPicker.maxDurations[2]) {
        durationOptionSelected = DurationOption.moreThanAnHour;
      } else if (DurationPicker.minDurations[3] <= avgInitialDur && avgInitialDur <= DurationPicker.maxDurations[3]) {
        durationOptionSelected = DurationOption.multipleHours;
      } else {
        Debug.logWarning("Unexpected duration of thing. Average at $avgInitialDur minutes");
      }
    }

    return SegmentedButton<DurationOption>(
      segments: <ButtonSegment<DurationOption>>[
        ButtonSegment<DurationOption>(value: DurationOption.fewMinutes, label: Text("< 5 ${localizedText(context).minuteShort(5)}."), icon: const Icon(Icons.timer_rounded)),
        ButtonSegment<DurationOption>(value: DurationOption.halfHour, label: Text("< 30 ${localizedText(context).minuteShort(30)}."), icon: const Icon(Icons.access_time_rounded)),
        ButtonSegment<DurationOption>(value: DurationOption.moreThanAnHour, label: Text("< 1:30 ${localizedText(context).hoursShort(1.5)}."), icon: const Icon(Icons.calendar_today_rounded)),
        ButtonSegment<DurationOption>(value: DurationOption.multipleHours, label: Text("> 1:30 ${localizedText(context).minuteShort(1.5)}."), icon: const Icon(Icons.calendar_month_rounded)),
      ],
      emptySelectionAllowed: durationOptionSelected == null,
      selected: durationOptionSelected != null ? <DurationOption>{durationOptionSelected!} : <DurationOption>{},
      onSelectionChanged: !validInitialValues
          ? null
          : (newSelection) {
              late int durationsOption;
              // By default there is only a single segment that can be selected at one time, so its value is always the first item in the selected set.
              switch (newSelection.first) {
                case DurationOption.fewMinutes:
                  durationsOption = 0;
                  break;
                case DurationOption.halfHour:
                  durationsOption = 1;
                  break;
                case DurationOption.moreThanAnHour:
                  durationsOption = 2;
                  break;
                case DurationOption.multipleHours:
                  durationsOption = 3;
                  break;
              }

              Duration minDuration = Duration(minutes: DurationPicker.minDurations[durationsOption]);
              Duration maxDuration = Duration(minutes: DurationPicker.maxDurations[durationsOption]);
              
              Debug.logDev("Updating the duration to $minDuration - $maxDuration");

              setState(() {
                durationOptionSelected = newSelection.first;
                widget.onUpdate(minDuration, maxDuration);
              });
            },
    );
  }
}
