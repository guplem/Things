import "package:flutter/material.dart";
import "package:things/global/widgets/data_widget.dart";
import "package:things/feature/duration/min_max_duration.dart";
import "package:things/flutter_essentials/library.dart";

enum DurationOption {
  short, // <5 min
  medium, // <30 min
  long, // < 1:30h
  veryLong, // > 1:30h
}

class DurationEditor extends DataWidget<Duration?, MinMaxDuration?> {
  static List<int> minDurations = [0, 5, 30, 90];
  static List<int?> maxDurations = [5, 30, 90, 240];
  final bool emptySelectionAllowed;

  // initialValue is the initialValueMax, the initialValueMin is calculated automatically
  const DurationEditor({
    super.key,
    required this.emptySelectionAllowed,
    required super.initialValue,
    required super.onUpdate,
  });

  @override
  State<DurationEditor> createState() => _DurationEditorState();
}

class _DurationEditorState extends State<DurationEditor> {
  DurationOption? durationOptionSelected;
  bool _hasUserEdited = false; // new flag to track user modification

  @override
  void initState() {
    super.initState();
    durationOptionSelected = _computeDurationOption(widget.initialValue);
  }

  @override
  void didUpdateWidget(covariant DurationEditor oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (!_hasUserEdited && oldWidget.initialValue != widget.initialValue) {
      durationOptionSelected = _computeDurationOption(widget.initialValue);
    }
  }

  DurationOption? _computeDurationOption(Duration? duration) {
    if (duration == null) {
      return null;
    }
    double minutes = duration!.inMinutes as double;
    if (DurationEditor.minDurations[0] <= minutes && minutes < DurationEditor.maxDurations[0]!) {
      return DurationOption.short;
    } else if (DurationEditor.minDurations[1] <= minutes && minutes < DurationEditor.maxDurations[1]!) {
      return DurationOption.medium;
    } else if (DurationEditor.minDurations[2] <= minutes && minutes < DurationEditor.maxDurations[2]!) {
      return DurationOption.long;
    } else if (DurationEditor.minDurations[3] <= minutes) {
      return DurationOption.veryLong;
    } else {
      Debug.logWarning("Unexpected duration of thing: $minutes minutes");
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<DurationOption>(
      segments: const <ButtonSegment<DurationOption>>[
        ButtonSegment<DurationOption>(value: DurationOption.short, label: Text("< 5'")),
        ButtonSegment<DurationOption>(value: DurationOption.medium, label: Text("< 30'")),
        ButtonSegment<DurationOption>(value: DurationOption.long, label: Text("< 1:30h")),
        ButtonSegment<DurationOption>(value: DurationOption.veryLong, label: Text("< 4h")),
      ],
      emptySelectionAllowed: widget.emptySelectionAllowed || durationOptionSelected == null,
      selected: durationOptionSelected != null ? <DurationOption>{durationOptionSelected!} : <DurationOption>{},
      showSelectedIcon: false,
      onSelectionChanged: durationOptionSelected == null && !widget.emptySelectionAllowed
          ? null
          : (newSelection) {
              int? durationsOption;
              // By default there is only a single segment that can be selected at one time, so its value is always the first item in the selected set.
              if (newSelection.isNotEmpty) {
                switch (newSelection.first) {
                  case DurationOption.short:
                    durationsOption = 0;
                    break;
                  case DurationOption.medium:
                    durationsOption = 1;
                    break;
                  case DurationOption.long:
                    durationsOption = 2;
                    break;
                  case DurationOption.veryLong:
                    durationsOption = 3;
                    break;
                }
              }

              Duration? minDuration = durationsOption == null ? null : Duration(minutes: DurationEditor.minDurations[durationsOption]);
              int? minutesMax = durationsOption == null ? null : DurationEditor.maxDurations[durationsOption];
              Duration? maxDuration = minutesMax == null ? null : Duration(minutes: minutesMax);

              setState(() {
                durationOptionSelected = newSelection.isNotEmpty ? newSelection.first : null;
                widget.onUpdate(MinMaxDuration(min: minDuration, max: maxDuration));
                _hasUserEdited = true;
              });
            },
    );
  }
}
