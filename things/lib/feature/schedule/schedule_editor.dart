import "package:flutter/material.dart";
import "package:intl/intl.dart";
import "package:things/custom_widgets/data_widget.dart";
import "package:things/feature/schedule/schedule_data.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/theme/theme_custom.dart";
import "package:weekday_selector/weekday_selector.dart";

class ScheduleEditor extends DataWidget {
  const ScheduleEditor({
    Key? key,
    required ScheduleData? initialValue,
    required Function(ScheduleData scheduleData) onUpdate,
  }) : super(
          key: key,
          onUpdate: onUpdate,
          initialValue: initialValue,
        );

  @override
  State<ScheduleEditor> createState() => _DateEditorState();
}

class _DateEditorState extends State<ScheduleEditor> {
  late DateTime? start, end;
  late WeeklySchedule weeklySchedule;

  @override
  void initState() {
    start = widget.initialValue.start;
    end = widget.initialValue.end;
    weeklySchedule = widget.initialValue.weeklySchedule;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: ThemeCustom.paddingHorizontal,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // START DATE
          Text(localizedText(context).startDate, style: ThemeCustom.textTheme(context).titleSmall),
          Text(localizedText(context).startDateDescription),
          Row(children: [
            TextButton(
                onPressed: () => showDatePicker(
                      initialDate: start ?? DateTime.now(),
                      firstDate: DateTime.now(),
                      // TimeOfDay.fromDateTime(DateTime.now().add(UserFS.getRemainingSessionTime(user: LoggedUserProvider.instance.user))),
                      lastDate: DateTime.now().add(const Duration(days: 365 * 10)),
                      helpText: localizedText(context).selectStartDate,
                      context: context,
                    ).then((DateTime? selected) {
                      if (selected != null) {
                        setState(() {
                          start = selected.copyWith(hour: start?.hour, minute: start?.minute);
                          widget.onUpdate(getUpdatedSchedule());
                        });
                      }
                    }),
                child: Text(start == null ? localizedText(context).setDate : DateFormat.yMMMd().format(start!))),
            const Gap.horizontal(),
            if (start != null)
              TextButton(
                  onPressed: () => showTimePicker(
                        initialTime: TimeOfDay.fromDateTime(DateTime.now()), // TimeOfDay.fromDateTime(DateTime.now().add(UserFS.getRemainingSessionTime(user: LoggedUserProvider.instance.user))),
                        helpText: localizedText(context).selectStartTime,
                        context: context,
                      ).then((TimeOfDay? selected) {
                        if (selected != null) {
                          setState(() {
                            start = (start ?? DateTime.now()).copyWith(hour: selected.hour, minute: selected.minute);
                            widget.onUpdate(getUpdatedSchedule());
                          });
                        }
                      }),
                  child: Text(DateFormat.Hm().format(start!))),
            // const Spacer(),
            if (start != null)
              IconButton(
                  onPressed: () => setState(() {
                        start = null;
                        widget.onUpdate(getUpdatedSchedule());
                      }),
                  icon: const Icon(Icons.remove_circle_rounded)),
          ]),

          const Divider(),
          // END DATE
          Text(localizedText(context).endDate, style: ThemeCustom.textTheme(context).titleSmall),
          Text(localizedText(context).endDateDescription),
          Row(children: [
            TextButton(
                onPressed: () => showDatePicker(
                      initialDate: end ?? DateTime.now(),
                      firstDate: DateTime.now(),
                      // TimeOfDay.fromDateTime(DateTime.now().add(UserFS.getRemainingSessionTime(user: LoggedUserProvider.instance.user))),
                      lastDate: DateTime.now().add(const Duration(days: 365 * 10)),
                      helpText: localizedText(context).selectEndDate,
                      context: context,
                    ).then((DateTime? selected) {
                      if (selected != null) {
                        setState(() {
                          end = selected.copyWith(hour: end?.hour, minute: end?.minute);
                          widget.onUpdate(getUpdatedSchedule());
                        });
                      }
                    }),
                child: Text(end == null ? localizedText(context).setDate : DateFormat.yMMMd().format(end!))),
            const Gap.horizontal(),
            if (end != null)
              TextButton(
                  onPressed: () => showTimePicker(
                        initialTime: TimeOfDay.fromDateTime(DateTime.now()), // TimeOfDay.fromDateTime(DateTime.now().add(UserFS.getRemainingSessionTime(user: LoggedUserProvider.instance.user))),
                        helpText: localizedText(context).selectEndTime,
                        context: context,
                      ).then((TimeOfDay? selected) {
                        if (selected != null) {
                          setState(() {
                            end = (end ?? DateTime.now()).copyWith(hour: selected.hour, minute: selected.minute);
                            widget.onUpdate(getUpdatedSchedule());
                          });
                        }
                      }),
                  child: Text(DateFormat.Hm().format(end!))),
            // const Spacer(),
            if (end != null)
              IconButton(
                  onPressed: () => setState(() {
                        end = null;
                        widget.onUpdate(getUpdatedSchedule());
                      }),
                  icon: const Icon(Icons.remove_circle_rounded)),
          ]),

          const Divider(),
          // WEEKLY SCHEDULE
          ...getWeekSchedule(context),
        ],
      ),
    );
  }

  ScheduleData getUpdatedSchedule() {
    return ScheduleData(start: start, end: end, weeklySchedule: weeklySchedule);
  }

  List<Widget> getWeekSchedule(BuildContext context) {
    return [
      ...List.generate(weeklySchedule.length, (index) {
        MapEntry<DayTimeFrame, WeekdaysSelection> timeFrame = weeklySchedule.elementAt(index);
        return Column(
          children: [
            Row(
              children: [
                Text(timeFrame.key.start.toFormattedString()),
                const Text(" - "),
                Text(timeFrame.key.end.toFormattedString()),
              ],
            ),
            Row(
              children: [
                Expanded(
                  child: WeekdaySelector(
                    weekdays: DateFormat.EEEE(currentLocaleString(context)).dateSymbols.WEEKDAYS,
                    shortWeekdays: DateFormat.EEEE(currentLocaleString(context)).dateSymbols.SHORTWEEKDAYS,
                    values: [
                      timeFrame.value.sunday,
                      timeFrame.value.monday,
                      timeFrame.value.tuesday,
                      timeFrame.value.wednesday,
                      timeFrame.value.thursday,
                      timeFrame.value.friday,
                      timeFrame.value.saturday
                    ],
                    onChanged: (int tapped) => setState(() => timeFrame.value.switchDay(tapped)),
                  ),
                ),
                const Gap.horizontal(),
                IconButton(
                  icon: const Icon(Icons.remove_circle_rounded),
                  onPressed: () {
                    setState(() {
                      weeklySchedule.remove(timeFrame.key);
                    });
                  },
                ),
              ],
            ),
          ],
        );
      }),
      IconButton(
        icon: const Icon(Icons.add_circle_rounded),
        onPressed: () {
          setState(() {
            weeklySchedule.add(const DayTimeFrame(start: TimeOfDay(hour: 0, minute: 0), end: TimeOfDay(hour: 23, minute: 59)), WeekdaysSelection.allDays());
          });
        },
      )
    ];
  }
}
