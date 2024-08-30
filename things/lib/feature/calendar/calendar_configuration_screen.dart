import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "package:things/feature/auth/logged_user_service.dart";
import "package:things/feature/schedule/schedule_data.dart";
import "package:things/feature/schedule/schedule_editor.dart";
import "package:things/feature/user/data/user_repository.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";

@RoutePage()
class CalendarConfigurationScreen extends StatelessWidget {
  const CalendarConfigurationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ScaffoldCustom(
      pageTitle: localizedText(context).calendarConfiguration,
      appBar: AppBar(title: Text(localizedText(context).calendarConfiguration)),
      body: SmartPaddingCenterColumn(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Gap.verticalNewSection(),
            Text(localizedText(context).calendarConfigurationDescription),
            const Gap.verticalNewSection(),
            ScheduleEditor(
              initialValue: !LoggedUserService().userIsLogged ? null : ScheduleData.fromUser(LoggedUserService().userNotifier.value!),
              onUpdate: (ScheduleData newValue) {
                UserRepository().updateCalendar(newCalendar: newValue);
              },
            ),
          ],
        ),
      ),
    );
  }
}
