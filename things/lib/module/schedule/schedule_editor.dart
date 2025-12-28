import "package:flutter/material.dart";
import "package:intl/intl.dart";
import "package:things/global/widgets/data_widget.dart";
import "package:things/module/schedule/schedule_data.dart";
import "package:things/module/schedule/week_schedule_editor.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/theme/app_icons.dart";
import "package:things/theme/theme_custom.dart";

class ScheduleEditor extends DataWidget<ScheduleData?, ScheduleData> {
  const ScheduleEditor({super.key, required super.initialValue, required super.onUpdate});

  @override
  State<ScheduleEditor> createState() => _DateEditorState();
}

class _DateEditorState extends State<ScheduleEditor> {
  late DateTime? start;
  late WeeklySchedule? weeklySchedule;
  bool _hasUserEdited = false;

  @override
  void initState() {
    super.initState();
    start = widget.initialValue?.start;
    weeklySchedule = widget.initialValue?.weeklySchedule.copy();
  }

  @override
  void didUpdateWidget(covariant ScheduleEditor oldWidget) {
    super.didUpdateWidget(oldWidget);

    // If the user hasn't edited and the initial value changed, update the local state
    if (!_hasUserEdited && oldWidget.initialValue != widget.initialValue) {
      setState(() {
        start = widget.initialValue?.start;
        weeklySchedule = widget.initialValue?.weeklySchedule.copy();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // START DATE
            Expanded(
              child: OutlinedCard(
                child: Column(
                  children: [
                    Text(localizedText(context).startDate, style: ThemeCustom.textTheme(context).titleSmall),
                    Wrap(
                      runAlignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        TextButton(
                          onPressed: () =>
                              showDatePicker(
                                initialDate: start ?? DateTime.now(),
                                firstDate: DateTime.now(),
                                lastDate: DateTime.now().add(const Duration(days: 365 * 10)),
                                helpText: localizedText(context).selectStartDate,
                                context: context,
                              ).then((DateTime? selected) {
                                if (selected != null) {
                                  DateTime date = start?.toLocal() ?? DateTime(0, 0, 0, 0, 0, 0, 0, 0); // So it is at 00:00
                                  setState(() {
                                    start = date.copyWith(year: selected.year, month: selected.month, day: selected.day);
                                    _hasUserEdited = true;
                                    widget.onUpdate(getUpdatedSchedule());
                                  });
                                }
                              }),
                          child: Text(start == null ? localizedText(context).setDate : DateFormat.yMMMd().format(start!.toLocal())),
                        ),
                        if (start != null)
                          TextButton(
                            onPressed: () =>
                                showTimePicker(
                                  initialTime: TimeOfDay.fromDateTime(DateTime.now()),
                                  helpText: localizedText(context).selectStartTime,
                                  context: context,
                                ).then((TimeOfDay? selected) {
                                  if (selected != null) {
                                    setState(() {
                                      start = (start!.toLocal()).copyWith(hour: selected.hour, minute: selected.minute);
                                      _hasUserEdited = true;
                                      widget.onUpdate(getUpdatedSchedule());
                                    });
                                  }
                                }),
                            child: Text(DateFormat.Hm().format(start!.toLocal())),
                          ),
                        // const Spacer(),
                        if (start != null)
                          IconButton(
                            onPressed: () => setState(() {
                              start = null;
                              _hasUserEdited = true;
                              widget.onUpdate(getUpdatedSchedule());
                            }),
                            icon: const Icon(AppIcons.remove),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),

        const Gap.vertical(),
        // WEEKLY SCHEDULE
        if (weeklySchedule?.isNotEmpty ?? false)
          ...weeklySchedule!.list!.map((WeekSchedule entry) {
            return OutlinedCard(
              child: WeekScheduleEditor(
                key: ValueKey(entry.id),
                initialValue: entry,
                onUpdate: (WeekSchedule? updatedSchedule) {
                  setState(() {
                    if (updatedSchedule == null) {
                      weeklySchedule!.remove(entry.id);
                    } else {
                      weeklySchedule!.update(updatedSchedule);
                    }
                    _hasUserEdited = true;
                    widget.onUpdate(getUpdatedSchedule());
                  });
                },
              ),
            );
          }),
        TextButton.icon(
          label: Text(localizedText(context).addWeeklySchedule),
          icon: const Icon(AppIcons.addCircle),
          onPressed: weeklySchedule == null
              ? null
              : () {
                  setState(() {
                    int startMin = 0;
                    late DayTimeFrame timeFrame;
                    // do {
                    timeFrame = DayTimeFrame(
                      start: TimeOfDay(hour: 0, minute: startMin),
                      end: const TimeOfDay(hour: 23, minute: 59),
                    );
                    // startMin ++;
                    // } while (weeklySchedule!.containsScheduleWithSameTimeFrame(timeFrame) && startMin < 10);
                    //if (!weeklySchedule!.containsScheduleWithSameTimeFrame(timeFrame))
                    {
                      weeklySchedule!.add(WeekSchedule.weekdays(timeFrame));
                      _hasUserEdited = true;
                      widget.onUpdate(getUpdatedSchedule());
                    }
                  });
                },
        ),
      ],
    );
  }

  ScheduleData getUpdatedSchedule() {
    return ScheduleData(start: start, weeklySchedule: weeklySchedule ?? WeeklySchedule());
  }
}
