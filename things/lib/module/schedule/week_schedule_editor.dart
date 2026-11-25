import "package:flutter/material.dart";
import "package:intl/intl.dart";
import "package:things/global/widgets/data_widget.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/theme/app_icons.dart";
import "package:weekday_selector/weekday_selector.dart";

class WeekScheduleEditor extends DataWidget<WeekSchedule?, WeekSchedule?> {
  const WeekScheduleEditor({super.key, required super.initialValue, required super.onUpdate, this.allowRemove = true});

  @override
  State<WeekScheduleEditor> createState() => _DateEditorState();

  final bool allowRemove;
}

class _DateEditorState extends State<WeekScheduleEditor> {
  late WeekSchedule? weekSchedule;
  bool _hasUserEdited = false;

  @override
  void initState() {
    super.initState();
    weekSchedule = widget.initialValue;
  }

  @override
  void didUpdateWidget(covariant WeekScheduleEditor oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Only update if the user hasn't made edits and the initial value changed
    if (!_hasUserEdited && oldWidget.initialValue != widget.initialValue) {
      weekSchedule = widget.initialValue;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            TextButton(
              onPressed: weekSchedule == null
                  ? null
                  : () {
                      showTimePicker(
                        context: context,
                        initialTime: weekSchedule!.timeFrame.start.toTimeOfDay(),
                        helpText: localizedText(context).selectStartTime,
                      ).then((TimeOfDay? selected) {
                        if (selected != null) {
                          setState(() {
                            weekSchedule = weekSchedule!.copyWith(timeFrame: weekSchedule!.timeFrame.copyWith(start: selected.toDayTime()));
                            _hasUserEdited = true;
                            widget.onUpdate(weekSchedule);
                          });
                        }
                      });
                    },
              child: Text(weekSchedule?.timeFrame.start.toStringFormatted ?? "XX:XX"),
            ),
            const Text(" - "),
            TextButton(
              onPressed: weekSchedule == null
                  ? null
                  : () {
                      showTimePicker(
                        context: context,
                        initialTime: weekSchedule!.timeFrame.end.toTimeOfDay(),
                        helpText: localizedText(context).selectEndTime,
                      ).then((TimeOfDay? selected) {
                        if (selected != null) {
                          setState(() {
                            weekSchedule = weekSchedule!.copyWith(timeFrame: weekSchedule!.timeFrame.copyWith(end: selected.toDayTime()));
                            _hasUserEdited = true;
                            widget.onUpdate(weekSchedule);
                          });
                        }
                      });
                    },
              child: Text(weekSchedule?.timeFrame.end.toStringFormatted ?? "XX:XX"),
            ),
            const Spacer(),
            if (widget.allowRemove)
              IconButton(
                tooltip: localizedText(context).remove,
                icon: const Icon(AppIcons.remove),
                onPressed: () {
                  _hasUserEdited = true;
                  widget.onUpdate(null);
                },
              ),
          ],
        ),
        const Gap.vertical(),
        Row(
          children: [
            Expanded(
              child: WeekdaySelector(
                weekdays: DateFormat.EEEE(currentLocaleString(context)).dateSymbols.WEEKDAYS,
                shortWeekdays: DateFormat.EEEE(currentLocaleString(context)).dateSymbols.SHORTWEEKDAYS,
                values: [
                  weekSchedule?.sunday,
                  weekSchedule?.monday,
                  weekSchedule?.tuesday,
                  weekSchedule?.wednesday,
                  weekSchedule?.thursday,
                  weekSchedule?.friday,
                  weekSchedule?.saturday,
                ],
                onChanged: weekSchedule == null
                    ? null
                    : (int tapped) => setState(() {
                        weekSchedule = weekSchedule!.getWithSwitchedDay(tapped);
                        _hasUserEdited = true;
                        widget.onUpdate(weekSchedule);
                      }),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
