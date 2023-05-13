import "package:flutter/material.dart";
import "package:things/custom_widgets/data_widget.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/flutter_essentials/library.dart";

enum DurationOption {
  fewMinutes, // <5 min
  halfHour, // <30 min
  moreThanAnHour, // < 1:30h
  multipleHours, // > 1:30h
}

class DurationEditor extends DataWidget {
  // static int get minutesInADay => 1440 /*Minutes in a day*/ - 5 /*Safety threshold*/;

  static List<int> minDurations = [0, 5, 30, 90];
  static List<int?> maxDurations = [5, 30, 90, null];
  final bool emptySelectionAllowed;

  // initialValue is the initialValueMax, the initialValueMin is calculated automatically
  const DurationEditor({
    Key? key,
    required this.emptySelectionAllowed,
    required Duration? initialValue,
    required Function(Duration? minDuration, Duration? maxDuration) onUpdate,
  }) : super(
          key: key,
          onUpdate: onUpdate,
          initialValue: initialValue,
        );

  @override
  State<DurationEditor> createState() => _DurationEditorState();
}

class _DurationEditorState extends State<DurationEditor> {
  DurationOption? durationOptionSelected;

  bool get validInitialValues {
    return widget.initialValue != null;
  }

  @override
  Widget build(BuildContext context) {
    if (validInitialValues && durationOptionSelected == null) {
      Duration? maxDur = widget.initialValue;

      if (maxDur == null) {
        durationOptionSelected = DurationOption.multipleHours;
      }

      if (durationOptionSelected == null) {
        double avgInitialDur = ((maxDur! - const Duration(minutes: 1)) + maxDur).inMinutes / 2.0;
        if (DurationEditor.minDurations[0] <= avgInitialDur && avgInitialDur <= DurationEditor.maxDurations[0]!) {
          durationOptionSelected = DurationOption.fewMinutes;
        } else if (DurationEditor.minDurations[1] <= avgInitialDur && avgInitialDur <= DurationEditor.maxDurations[1]!) {
          durationOptionSelected = DurationOption.halfHour;
        } else if (DurationEditor.minDurations[2] <= avgInitialDur && avgInitialDur <= DurationEditor.maxDurations[2]!) {
          durationOptionSelected = DurationOption.moreThanAnHour;
        } else if (DurationEditor.minDurations[3] <= avgInitialDur) {
          durationOptionSelected = DurationOption.multipleHours;
        } else {
          Debug.logWarning(true, "Unexpected duration of thing. Average at $avgInitialDur minutes");
        }
      }
    }

    return SegmentedButton<DurationOption>(
      segments: <ButtonSegment<DurationOption>>[
        ButtonSegment<DurationOption>(value: DurationOption.fewMinutes, label: Text("< 5 ${localizedText(context).minuteShort(5)}."), icon: const Icon(Icons.timer_rounded)),
        ButtonSegment<DurationOption>(value: DurationOption.halfHour, label: Text("< 30 ${localizedText(context).minuteShort(30)}."), icon: const Icon(Icons.access_time_rounded)),
        ButtonSegment<DurationOption>(value: DurationOption.moreThanAnHour, label: Text("< 1:30 ${localizedText(context).hoursShort(1.5)}."), icon: const Icon(Icons.calendar_today_rounded)),
        ButtonSegment<DurationOption>(value: DurationOption.multipleHours, label: Text("> 1:30 ${localizedText(context).minuteShort(1.5)}."), icon: const Icon(Icons.calendar_month_rounded)),
      ],
      emptySelectionAllowed: widget.emptySelectionAllowed || durationOptionSelected == null,
      selected: durationOptionSelected != null ? <DurationOption>{durationOptionSelected!} : <DurationOption>{},
      onSelectionChanged: !validInitialValues && !widget.emptySelectionAllowed
          ? null
          : (newSelection) {
              int? durationsOption;
              // By default there is only a single segment that can be selected at one time, so its value is always the first item in the selected set.
              if (newSelection.isNotEmpty) {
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
              }

              Duration? minDuration = durationsOption == null ? null : Duration(minutes: DurationEditor.minDurations[durationsOption]);
              int? minutesMax = durationsOption == null ? null : DurationEditor.maxDurations[durationsOption];
              Duration? maxDuration = minutesMax == null ? null : Duration(minutes: minutesMax);

              setState(() {
                durationOptionSelected = newSelection.isNotEmpty ? newSelection.first : null;
                widget.onUpdate(minDuration, maxDuration);
              });
            },
    );
  }
}
