import "package:flutter/material.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/module/auth/logged_user_service.dart";
import "package:things/module/prioritization_algorithm.dart";
import "package:things/module/thing/data/thing_fs.dart";
import "package:things/module/thing/data/thing_repository.dart";
import "package:things/module/user/data/user_repository.dart";

void showSessionDurationPicker(BuildContext context, {bool isSessionStartFlow = false}) {
  showTimePicker(
    initialTime: TimeOfDay.fromDateTime(DateTime.now().add(Duration(hours: 1))),
    helpText: localizedText(context).sessionEndTimeQuestion,
    context: context,
  ).then((TimeOfDay? selected) {
    if (!context.mounted) return;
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
      final Duration newSessionDuration = durationToday.isNegative ? durationTomorrow : durationToday;
      UserRepository().updateSessionDuration(newSessionDuration: newSessionDuration);

      // Check if there's an active thing and if the new duration is shorter than its estimated duration
      final ThingFS? activeThing = ThingRepository().rawData.firstWhereOrNull(
        (ThingFS thing) => thing.id == LoggedUserService().userNotifier.value!.activeThing,
      );

      if (activeThing != null && newSessionDuration < activeThing.durationMax) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(localizedText(context).doYouWantToGetANewActiveThing),
            duration: const Duration(seconds: 5),
            action: SnackBarAction(
              label: localizedText(context).yes,
              onPressed: () {
                ScaffoldMessenger.of(context).hideCurrentSnackBar();
                UserRepository().updateActiveThing(newThing: null, removeActiveThingIfEqualsGivenThing: true);
                PrioritizationAlgorithm.updateActiveThing(context);
              },
            ),
            showCloseIcon: true,
          ),
        );
      } else if (activeThing == null && selected != TimeOfDay.fromDateTime(now)) {
        // Delay it to ensure that the session duration has been properly updated
        Future.delayed(const Duration(milliseconds: 500), () {
          if (!context.mounted) return;
          PrioritizationAlgorithm.updateActiveThing(context, isFirstThingInSession: isSessionStartFlow);
        });
      }
    }
  });
}
