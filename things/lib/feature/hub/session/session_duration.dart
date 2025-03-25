// ignore_for_file: unused_import

import "dart:async";
import "package:flutter/material.dart";
import "package:things/feature/auth/logged_user_service.dart";
import "package:things/feature/user/data/user_fs.dart";
import "package:things/feature/user/session_duration.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/theme/theme_custom.dart";

class SessionDuration extends StatefulWidget {
  const SessionDuration({
    super.key,
  });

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
          child: Text(
            localizedText(context).sessionRemainingTime,
            style: ThemeCustom.textTheme(context).titleLarge,
          ),
        ),
        FilledButton.tonalIcon(
          icon: const Icon(Icons.timer_outlined),
          onPressed: () => showSessionDurationPicker(context),
          label: ValueListenableBuilder<UserFS?>(
            valueListenable: LoggedUserService().userNotifier,
            builder: (BuildContext context, UserFS? user, Widget? child) {
              Duration remainingTime = user!.remainingAvailableTime();
              if (remainingTime.inSeconds <= 0) {
                return Text(localizedText(context).select);
              }
              return Text(remainingTime.asStringFormatted);
            },
          ),
        ),
      ],
    );
  }
}
