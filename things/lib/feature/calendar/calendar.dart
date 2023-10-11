import "package:flutter/material.dart";
import "package:things/feature/auth/logged_user_provider.dart";
import "package:things/feature/schedule/schedule_data.dart";
import "package:things/feature/schedule/schedule_editor.dart";
import "package:things/feature/thing/model/thing_fs.dart";

class Calendar extends StatefulWidget {
  const Calendar({super.key, this.highlightedThings});

  final List<ThingFS>? highlightedThings;

  @override
  State<Calendar> createState() => _CalendarState();
}

class _CalendarState extends State<Calendar> {
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ScheduleEditor(
          initialValue: !LoggedUserProvider.instance.userIsLogged ? null : ScheduleData.fromUser(LoggedUserProvider.instance.user),
          onUpdate: (ScheduleData newValue) => setState(() {
            LoggedUserProvider.instance.setAndNotifyIfUpdated(LoggedUserProvider.instance.user.copyWith(calendar: newValue));
          }),
        ),

        const Placeholder(),
      ],
    );
  }
}
