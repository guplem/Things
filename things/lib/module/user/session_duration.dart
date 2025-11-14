import "package:flutter/material.dart";
import "package:things/module/auth/logged_user_service.dart";
import "package:things/module/user/data/user_repository.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/module/prioritization_algorithm.dart";

void showSessionDurationPicker(BuildContext context) {
  showTimePicker(
    initialTime: TimeOfDay.fromDateTime(
      DateTime.now(),
    ), // TimeOfDay.fromDateTime(DateTime.now().add(UserFS.getRemainingSessionTime(user: LoggedUserProvider().user))),
    helpText: localizedText(context).sessionEndTimeQuestion,
    context: context,
  ).then((TimeOfDay? selected) {
    if (selected != null) {
      TimeOfDay t = selected; // The given TimeOfDay object
      final now = DateTime.now();
      final durationToday = DateTime(now.year, now.month, now.day, t.hour, t.minute, now.second, now.millisecond, now.microsecond).difference(now);
      final durationTomorrow = DateTime(
        now.year,
        now.month,
        now.day + 1,
        t.hour,
        t.minute,
        now.second,
        now.millisecond,
        now.microsecond,
      ).difference(now);
      UserRepository().updateSessionDuration(newSessionDuration: durationToday.isNegative ? durationTomorrow : durationToday);
      if (LoggedUserService().userNotifier.value!.activeThing == null && selected != TimeOfDay.fromDateTime(now)) {
        // Delay it to ensure that the session duration has been properly updated
        Future.delayed(const Duration(milliseconds: 500), () => PrioritizationAlgorithm.updateActiveThing(context));
      }
    }
  });
}
