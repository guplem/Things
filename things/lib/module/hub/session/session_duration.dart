// ignore_for_file: unused_import

import "dart:async";

import "package:flutter/material.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/module/auth/logged_user_service.dart";
import "package:things/module/hub/active_thing/active_thing_helper.dart";
import "package:things/module/thing/data/thing_fs.dart";
import "package:things/module/thing/data/thing_repository.dart";
import "package:things/module/user/data/user_fs.dart";
import "package:things/module/user/data/user_repository.dart";
import "package:things/module/user/session_duration.dart";
import "package:things/router/app_router.dart";
import "package:things/theme/app_icons.dart";
import "package:things/theme/theme_custom.dart";

class SessionDuration extends StatefulWidget {
  const SessionDuration({super.key});

  @override
  State<SessionDuration> createState() => _SessionDurationState();
}

class _SessionDurationState extends State<SessionDuration> {
  late Timer timer;

  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() {}); // To update session timer (and maybe others)
    });
  }

  @override
  void dispose() {
    timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: ThemeCustom.spaceVertical),
          child: Text(localizedText(context).sessionRemainingTime, style: ThemeCustom.textTheme(context).titleLarge),
        ),
        ValueListenableBuilder<UserFS?>(
          valueListenable: LoggedUserService().userNotifier,
          builder: (BuildContext context, UserFS? user, Widget? child) {
            Duration remainingTime = user!.getRemainingSessionTime(date: DateTime.now());
            return Row(
              children: [
                FilledButton.tonalIcon(
                  icon: const Icon(AppIcons.timerOutlined),
                  onPressed: () => showSessionDurationPicker(context),
                  label: (remainingTime.inSeconds <= 0) ? Text(localizedText(context).select) : Text(remainingTime.asStringFormatted),
                ),
                if (remainingTime.inSeconds > 0) Gap.horizontal(),
                if (remainingTime.inSeconds > 0)
                  OutlinedButton.icon(
                    icon: const Icon(AppIcons.clear),
                    onPressed: () => _handleEndSession(context),
                    label: Text(localizedText(context).endSession),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }

  Future<void> _handleEndSession(BuildContext context) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(localizedText(context).endSession),
          content: Text(localizedText(context).areYouSureEndSession),
          actions: [
            TextButton(onPressed: () => AppRouter().maybePop(false), child: Text(localizedText(context).cancel)),
            TextButton(onPressed: () => AppRouter().maybePop(true), child: Text(localizedText(context).yes)),
          ],
        );
      },
    );

    // Do nothing if the user cancels the end-session confirmation.
    if (confirmed != true) return;

    // End the session regardless of the active-Thing choice below.
    UserRepository().updateSessionDuration(newSessionDuration: Duration.zero);

    // One-shot read of the current active Thing so we can name it and pass it to the removal flow.
    final ThingFS? activeThing = ThingRepository().rawData.firstWhereOrNull(
      (ThingFS thing) => thing.id == LoggedUserService().userNotifier.value?.activeThing,
    );
    // No active Thing: ending the session behaves exactly as before, with no extra dialog.
    if (activeThing == null) return;

    if (!context.mounted) return;
    final bool? removeActiveThing = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(localizedText(context).removeSomething(localizedText(context).activeThing)),
          content: Text(localizedText(context).removeActiveThingOnEndSessionQuestion(activeThing.nameFormatted)),
          actions: [
            TextButton(onPressed: () => AppRouter().maybePop(false), child: Text(localizedText(context).no)),
            TextButton(onPressed: () => AppRouter().maybePop(true), child: Text(localizedText(context).yes)),
          ],
        );
      },
    );

    if (removeActiveThing != true) return;

    if (!context.mounted) return;
    // Reuses the "I couldn't finish" flow: clears the active Thing, optionally records remaining time, never rejects it.
    await handleCouldNotFinish(context, activeThing);
  }
}
