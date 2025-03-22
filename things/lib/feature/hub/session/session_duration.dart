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
      children: [
        const Gap.vertical(),
        Wrap(
          spacing: ThemeCustom.spaceHorizontal,
          runSpacing: ThemeCustom.spaceVertical,
          crossAxisAlignment: WrapCrossAlignment.center,
          alignment: WrapAlignment.center,
          runAlignment: WrapAlignment.center,
          children: [
            Text("${localizedText(context).sessionRemainingTime}:"),
            OutlinedButton(
              onPressed: () => showSessionDurationPicker(context),
              child: ValueListenableBuilder<UserFS?>(
                valueListenable: LoggedUserService().userNotifier,
                builder: (BuildContext context, UserFS? user, Widget? child) {
                  Duration remainingTime = user!.remainingAvailableTime();
                  if (remainingTime.inSeconds <= 0) return Text(localizedText(context).select);
                  return Text(remainingTime.asStringFormatted);
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}
