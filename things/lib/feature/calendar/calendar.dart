import "package:flutter/material.dart";
import "package:things/feature/auth/logged_user_provider.dart";
import "package:things/feature/calendar/things_block/calendar_block_model.dart";
import "package:things/feature/schedule/schedule_data.dart";
import "package:things/feature/schedule/schedule_editor.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/feature/user/model/user_fs.dart";
import "package:things/feature/calendar/calendar_schedule.dart";
import "package:things/feature/calendar/things_block/calendar_block_widget.dart";
import "package:things/flutter_essentials/library.dart";

class Calendar extends StatefulWidget {
  const Calendar({super.key, this.highlightedThings});

  final List<ThingFS>? highlightedThings;

  @override
  State<Calendar> createState() => _CalendarState();
}

class _CalendarState extends State<Calendar> {
  List<CalendarBlock> entries = [];

  @override
  Widget build(BuildContext context) {
    return SmartPaddingCenterColumn(
      child: ListView.builder(
        shrinkWrap: true,
        itemCount: entries.length + 2, // Add 2 for ScheduleEditor and Refresh button
        itemBuilder: (BuildContext context, int index) {
          if (index == 0) {
            return ScheduleEditor(
              initialValue: !LoggedUserProvider.instance.userIsLogged
                  ? null
                  : ScheduleData.fromUser(LoggedUserProvider.instance.user),
              onUpdate: (ScheduleData newValue) {
                UserFS.updateCalendar(newCalendar: newValue);
              },
            );
          } else if (index == 1) {
            return ElevatedButton(
              onPressed: () {
                CalendarSchedule.getEntries().then((value) => setState(() {
                  entries = value ?? [];
                }));
              },
              child: const Text("Refresh"),
            );
          }
          index -= 2; // Adjust the index for CalendarBlockWidget
          if (index < entries.length) {
            return CalendarBlockWidget(
              block: entries[index],
              highlightedThings: widget.highlightedThings
                  ?.where((element) => entries[index].things.contains(element))
                  .toList(),
            );
          }
          return null; // Return null for any unexpected index (shouldn't happen)
        },
      ),
    );
  }
}
