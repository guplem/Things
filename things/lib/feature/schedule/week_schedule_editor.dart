import "package:flutter/material.dart";
import "package:intl/intl.dart";
import "package:things/custom_widgets/data_widget.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:weekday_selector/weekday_selector.dart";

class WeekScheduleEditor extends DataWidget {
  const WeekScheduleEditor({
    Key? key,
    required MapEntry<String, WeekSchedule>? initialValue,
    required Function(MapEntry<String, WeekSchedule>? weekSchedule) onUpdate,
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
  late WeekSchedule? weekdaysSelection;

  @override
  void initState() {
    weekdaysSelection = widget.initialValue?.value;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Text(weekdaysSelection?.timeFrame.start.toFormattedString() ?? "XX:XX"),
            const Text(" - "),
            Text(weekdaysSelection?.timeFrame.end.toFormattedString() ?? "XX:XX"),
          ],
        ),
        Row(
          children: [
            Expanded(
              child: WeekdaySelector(
                weekdays: DateFormat.EEEE(currentLocaleString(context)).dateSymbols.WEEKDAYS,
                shortWeekdays: DateFormat.EEEE(currentLocaleString(context)).dateSymbols.SHORTWEEKDAYS,
                values: [
                  weekdaysSelection?.sunday,
                  weekdaysSelection?.monday,
                  weekdaysSelection?.tuesday,
                  weekdaysSelection?.wednesday,
                  weekdaysSelection?.thursday,
                  weekdaysSelection?.friday,
                  weekdaysSelection?.saturday,
                ],
                onChanged: weekdaysSelection == null
                    ? null
                    : (int tapped) => setState(() {
                          weekdaysSelection?.switchDay(tapped);
                          widget.onUpdate(MapEntry<DayTimeFrame, WeekSchedule>(weekdaysSelection!.timeFrame, weekdaysSelection!));
                        }),
              ),
            ),
            if (widget.allowRemove) const Gap.horizontal(),
            if (widget.allowRemove)
              IconButton(
                icon: const Icon(Icons.remove_circle_rounded),
                onPressed: () => widget.onUpdate(null),
              ),
          ],
        ),
      ],
    );
  }
}
