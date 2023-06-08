import "package:flutter/material.dart";
import "package:intl/intl.dart";
import "package:things/custom_widgets/data_widget.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:weekday_selector/weekday_selector.dart";

class WeekScheduleEditor extends DataWidget {
  const WeekScheduleEditor({
    Key? key,
    required WeekSchedule? initialValue,
    required Function(WeekSchedule? weekSchedule) onUpdate,
    this.allowRemove = true,
  }) : super(
          key: key,
          onUpdate: onUpdate,
          initialValue: initialValue,
        );

  @override
  State<WeekScheduleEditor> createState() => _DateEditorState();

  final bool allowRemove;
}

class _DateEditorState extends State<WeekScheduleEditor> {
  late WeekSchedule? weekSchedule;

  @override
  void initState() {
    weekSchedule = widget.initialValue;
    super.initState();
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
                          initialTime: weekSchedule!.timeFrame.start,
                          helpText: localizedText(context).selectStartTime,
                        ).then((TimeOfDay? selected) {
                          if (selected != null) {
                            setState(() {
                              weekSchedule = weekSchedule!.copyWith(timeFrame: weekSchedule!.timeFrame.copyWith(start: selected));
                              widget.onUpdate(weekSchedule);
                            });
                          }
                        });
                      },
                child: Text(weekSchedule?.timeFrame.start.toFormattedString() ?? "XX:XX")),
            const Text(" - "),
            TextButton(
                onPressed: weekSchedule == null
                    ? null
                    : () {
                        showTimePicker(
                          context: context,
                          initialTime: weekSchedule!.timeFrame.end,
                          helpText: localizedText(context).selectEndTime,
                        ).then((TimeOfDay? selected) {
                          if (selected != null) {
                            setState(() {
                              weekSchedule = weekSchedule!.copyWith(timeFrame: weekSchedule!.timeFrame.copyWith(end: selected));
                              widget.onUpdate(weekSchedule);
                            });
                          }
                        });
                      },
                child: Text(weekSchedule?.timeFrame.end.toFormattedString() ?? "XX:XX")),
            const Spacer(),
            if (widget.allowRemove)
              IconButton(
                tooltip: localizedText(context).remove,
                icon: const Icon(Icons.remove_circle_rounded),
                onPressed: () => widget.onUpdate(null),
              )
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
