// ignore_for_file: unused_import

import "dart:async";

import "package:flutter/material.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/module/auth/logged_user_service.dart";
import "package:things/module/user/data/user_fs.dart";
import "package:things/module/user/data/user_repository.dart";
import "package:things/module/user/session_duration.dart";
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
            Duration remainingTime = user!.getRemainingSessionTime();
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
                    onPressed: () => {
                      showDialog<bool>(
                        context: context,
                        builder: (BuildContext dialogContext) {
                          return AlertDialog(
                            title: Text(localizedText(context).endSession),
                            content: Text(localizedText(context).areYouSureEndSession),
                            actions: [
                              TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: Text(localizedText(context).cancel)),
                              TextButton(onPressed: () => Navigator.of(dialogContext).pop(true), child: Text(localizedText(context).yes)),
                            ],
                          );
                        },
                      ).then((bool? confirmed) {
                        if (confirmed == true) {
                          UserRepository().updateSessionDuration(newSessionDuration: Duration.zero);
                        }
                      }),
                    },
                    label: Text(localizedText(context).endSession),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}
