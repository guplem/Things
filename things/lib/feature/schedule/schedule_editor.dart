import "package:flutter/material.dart";
import "package:intl/intl.dart";
import "package:things/global/widgets/data_widget.dart";
import "package:things/feature/schedule/schedule_data.dart";
import "package:things/feature/schedule/week_schedule_editor.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/theme/theme_custom.dart";

class ScheduleEditor extends DataWidget<ScheduleData?, ScheduleData> {
  const ScheduleEditor({
    super.key,
    required super.initialValue,
    required super.onUpdate,
  });

  @override
  State<ScheduleEditor> createState() => _DateEditorState();
}

class _DateEditorState extends State<ScheduleEditor> {
  late DateTime? start;
  late WeeklySchedule? weeklySchedule;
  bool _hasUserEdited = false;

  @override
  void initState() {
    start = widget.initialValue?.start;
    weeklySchedule = widget.initialValue?.weeklySchedule.copy();
    super.initState();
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
                    Wrap(runAlignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center, children: [
                      TextButton(
                          onPressed: () => showDatePicker(
                                initialDate: start ?? DateTime.now(),
                                firstDate: DateTime.now(),
                                // TimeOfDay.fromDateTime(DateTime.now().add(UserFS.getRemainingSessionTime(user: LoggedUserProvider().user))),
                                lastDate: DateTime.now().add(const Duration(days: 365 * 10)),
                                helpText: localizedText(context).selectStartDate,
                                context: context,
                              ).then((DateTime? selected) {
                                if (selected != null) {
                                  setState(() {
                                    start = selected.copyWith(hour: start?.hour, minute: start?.minute);
                                    _hasUserEdited = true;
                                    widget.onUpdate(getUpdatedSchedule());
                                  });
                                }
                              }),
                          child: Text(start == null ? localizedText(context).setDate : DateFormat.yMMMd().format(start!.toLocal()))),
                      if (start != null)
                        TextButton(
                            onPressed: () => showTimePicker(
                                  initialTime: TimeOfDay.fromDateTime(DateTime.now()), // TimeOfDay.fromDateTime(DateTime.now().add(UserFS.getRemainingSessionTime(user: LoggedUserProvider().user))),
                                  helpText: localizedText(context).selectStartTime,
                                  context: context,
                                ).then((TimeOfDay? selected) {
                                  if (selected != null) {
                                    setState(() {
                                      start = (start ?? DateTime.now()).copyWith(hour: selected.hour, minute: selected.minute);
                                      _hasUserEdited = true;
                                      widget.onUpdate(getUpdatedSchedule());
                                    });
                                  }
                                }),
                            child: Text(DateFormat.Hm().format(start!.toLocal()))),
                      // const Spacer(),
                      if (start != null)
                        IconButton(
                            onPressed: () => setState(() {
                                  start = null;
                                  _hasUserEdited = true;
                                  widget.onUpdate(getUpdatedSchedule());
                                }),
                            icon: const Icon(Icons.remove_circle_rounded)),
                    ]),
                  ],
                ),
              ),
            ),
            // END DATE
            // Expanded(
            //   child: OutlinedCard(
            //     child: Column(
            //       children: [
            //         Text(localizedText(context).endDate, style: ThemeCustom.textTheme(context).titleSmall),
            //         Wrap(runAlignment: WrapAlignment.center, crossAxisAlignment: WrapCrossAlignment.center, children: [
            //           TextButton(
            //               onPressed: () => showDatePicker(
            //                 initialDate: end ?? DateTime.now(),
            //                 firstDate: DateTime.now(),
            //                 // TimeOfDay.fromDateTime(DateTime.now().add(UserFS.getRemainingSessionTime(user: LoggedUserProvider().user))),
            //                 lastDate: DateTime.now().add(const Duration(days: 365 * 10)),
            //                 helpText: localizedText(context).selectEndDate,
            //                 context: context,
            //               ).then((DateTime? selected) {
            //                 if (selected != null) {
            //                   setState(() {
            //                     end = selected.copyWith(hour: end?.hour, minute: end?.minute);
            //                     widget.onUpdate(getUpdatedSchedule());
            //                   });
            //                 }
            //               }),
            //               child: Text(end == null ? localizedText(context).setDate : DateFormat.yMMMd().format(end!.toLocal()))),
            //           if (end != null)
            //             TextButton(
            //                 onPressed: () => showTimePicker(
            //                   initialTime: TimeOfDay.fromDateTime(DateTime.now()),
            //                   // TimeOfDay.fromDateTime(DateTime.now().add(UserFS.getRemainingSessionTime(user: LoggedUserProvider().user))),
            //                   helpText: localizedText(context).selectEndTime,
            //                   context: context,
            //                 ).then((TimeOfDay? selected) {
            //                   if (selected != null) {
            //                     setState(() {
            //                       end = (end ?? DateTime.now()).copyWith(hour: selected.hour, minute: selected.minute);
            //                       widget.onUpdate(getUpdatedSchedule());
            //                     });
            //                   }
            //                 }),
            //                 child: Text(DateFormat.Hm().format(end!.toLocal()))),
            //           // const Spacer(),
            //           if (end != null)
            //             IconButton(
            //                 onPressed: () => setState(() {
            //                   end = null;
            //                   widget.onUpdate(getUpdatedSchedule());
            //                 }),
            //                 icon: const Icon(Icons.remove_circle_rounded)),
            //         ]),
            //       ],
            //     ),
            //   ),
            // ),
          ],
        ),

        const Gap.vertical(),
        // WEEKLY SCHEDULE
        // Text("Schedule equal? ${widget.initialValue?.weeklySchedule.copy() == weeklySchedule}" ),
        // Text("initialValue: ${widget.initialValue?.weeklySchedule?.toJson()}" ),
        // Text("newValue: ${weeklySchedule?.toJson()}" ),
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
                  }),
            );
          }),
        TextButton.icon(
          label: Text(localizedText(context).addWeeklySchedule),
          icon: const Icon(Icons.add_circle_rounded),
          onPressed: weeklySchedule == null
              ? null
              : () {
                  setState(() {
                    int startMin = 0;
                    late DayTimeFrame timeFrame;
                    // do {
                    timeFrame = DayTimeFrame(start: TimeOfDay(hour: 0, minute: startMin), end: const TimeOfDay(hour: 23, minute: 59));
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
        )
      ],
    );
  }

  ScheduleData getUpdatedSchedule() {
    return ScheduleData(start: start, weeklySchedule: weeklySchedule ?? WeeklySchedule());
  }
}
