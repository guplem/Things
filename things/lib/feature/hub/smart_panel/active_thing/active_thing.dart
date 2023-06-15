import "dart:async";
import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "package:things/feature/auth/logged_user_provider.dart";
import "package:things/feature/hub/smart_panel/active_thing/no_active_thing.dart";
import "package:things/feature/hub/smart_panel/active_thing/yes_active_thing.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/feature/user/model/user_fs.dart";
import "package:things/feature/user/session_duration.dart";
import "package:things/router/app_router.gr.dart";
import "package:things/theme/theme_custom.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";

class ActiveThing extends StatelessWidget {
  const ActiveThing({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<ThingFS?>(
        stream: ThingFS.activeThingOfUserStream(user: getProvider<LoggedUserProvider>(context, listen: true).user),
        builder: (context, thingSnapshot) {
          ThingFS? thing = thingSnapshot.data;
          return Column(
            children: [
              CustomCard(
                elevation: 0,
                color: ThemeCustom.colorScheme(context).background,
                textColor: ThemeCustom.colorScheme(context).onBackground,
                onTap: thing != null ? () => context.router.navigate(ThingRoute(thing: thing, thingId: thing.id!, groupId: thing.groupId)) : null,
                child: Builder(builder: (context) {
                  if (thingSnapshot.hasError) {
                    return Text(localizedText(context).somethingWentWrongWith("active thing stream: ${thingSnapshot.error}"));
                  }

                  if (thingSnapshot.connectionState == ConnectionState.waiting && !thingSnapshot.hasData) {
                    return const Center(
                        child: Padding(
                      padding: EdgeInsets.symmetric(vertical: ThemeCustom.spaceVertical * 2),
                      child: LoadingSpinnerIndicator(/*text: localizedText(context).loading("")*/),
                    ));
                  }

                  if (thing == null) {
                    // The user does not have an active thing right now
                    return const NoActiveThing();
                  }

                  if (thing.id == null) {
                    return const Text("How did this happen? A thing without ID is the active one");
                  }

                  // The user does have an active thing now
                  return YesActiveThing(thing: thing);
                }),
              ),
              const SessionDuration(),
            ],
          );
        });
  }
}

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
          crossAxisAlignment: WrapCrossAlignment.center,
          alignment: WrapAlignment.center,
          runAlignment: WrapAlignment.center,
          children: [
            Text("${localizedText(context).sessionRemainingTime}: "),
            OutlinedButton(
              onPressed: () => showSessionDurationPicker(context),
              child: Builder(builder: (context) {
                Duration remainingTime = UserFS.getRemainingSessionTime(user: getProvider<LoggedUserProvider>(context, listen: true).user);
                if (remainingTime.inSeconds <= 0) return Text(localizedText(context).select);
                return Text(remainingTime.toStringFormatted());
              }),
            ),
          ],
        ),
      ],
    );
  }
}
