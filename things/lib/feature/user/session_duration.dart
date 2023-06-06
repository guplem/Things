import "package:flutter/material.dart";
import "package:things/feature/user/model/user_fs.dart";
import "package:things/l10n/wrapper.dart";

void showSessionDurationPicker(BuildContext context) {
  showTimePicker(
    initialTime: TimeOfDay.fromDateTime(DateTime.now()), // TimeOfDay.fromDateTime(DateTime.now().add(UserFS.getRemainingSessionTime(user: LoggedUserProvider.instance.user))),
    helpText: localizedText(context).sessionEndTimeQuestion,
    context: context,
  ).then((TimeOfDay? selected) {
    if (selected != null) {
      TimeOfDay t = selected; // The given TimeOfDay object
      final now = DateTime.now();
      final durationToday = DateTime(now.year, now.month, now.day, t.hour, t.minute, now.second, now.millisecond, now.microsecond).difference(now);
      final durationTomorrow = DateTime(now.year, now.month, now.day + 1, t.hour, t.minute, now.second, now.millisecond, now.microsecond).difference(now);
      UserFS.updateSessionDuration(newSessionDuration: durationToday.isNegative ? durationTomorrow : durationToday);
    }
  });
}