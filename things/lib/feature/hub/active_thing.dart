import "dart:async";

import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "package:flutter_linkify/flutter_linkify.dart";
import "package:things/feature/auth/logged_user_provider.dart";
import "package:things/feature/duration/duration_helper.dart";
import "package:things/feature/group/model/group_fs.dart";
import "package:things/feature/priority/priority_helper.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/feature/user/model/user_fs.dart";
import "package:things/router/app_router.gr.dart";
import "package:things/theme/theme_custom.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:url_launcher/url_launcher.dart";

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

                  if (thingSnapshot.connectionState == ConnectionState.waiting) {
                    return Center(
                        child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: ThemeCustom.spaceVertical * 2),
                      child: Text(
                          style: TextStyle(color: ThemeCustom.colorScheme(context).onPrimaryContainer),
                          localizedText(context).loading("${localizedText(context).active} ${localizedText(context).thing(1)}")),
                    ));
                  }

                  if (thing == null) {
                    // The user does not have an active thing right now
                    return noActiveThing(context);
                  }

                  if (thing.id == null) {
                    return const Text("How did this happen? A thing without ID is the active one");
                  }

                  // The user does have an active thing now
                  return yesActiveThing(context, thing);
                }),
              ),
              const SessionDuration(),
            ],
          );
        });
  }

  Widget noActiveThing(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: ThemeCustom.spaceHorizontal * 5, vertical: ThemeCustom.spaceVertical * 2),
          child: Tooltip(
            message: localizedText(context).getNewActiveThingExplanation,
            child: FilledButton(
              onPressed: () {
                List<ThingFS> prioritizedThings = LoggedUserProvider.instance.thingsPrioritized;
                if (prioritizedThings.isNotEmpty) {
                  ThingFS selectedThing = (LoggedUserProvider.instance.thingsPrioritized).first;
                  UserFS.updateActiveThing(newThing: selectedThing, removeActiveThingIfEqualsGivenThing: false);
                } else {
                  showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                            title: Text(localizedText(context).noThingToActivateFound),
                            content: Text(localizedText(context).noThingToActivateFoundExplanation),
                            actions: [
                              TextButton(onPressed: () => context.router.pop(), child: Text(localizedText(context).close)),
                            ],
                          ));
                }
              },
              child: Text(localizedText(context).getNewActiveThing),
            ),
          ),
        ),
      ],
    );
  }

  Widget yesActiveThing(BuildContext context, ThingFS thing) {
    return Column(
      children: [
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                runAlignment: WrapAlignment.spaceBetween,
                spacing: ThemeCustom.spaceHorizontal * 2,
                runSpacing: ThemeCustom.spaceVertical,
                children: [
                  FutureBuilder<GroupFS?>(
                      future: GroupFS.groupFuture(groupId: thing.groupId),
                      builder: (BuildContext context, AsyncSnapshot<GroupFS?> snapshot) {
                        GroupFS? group = snapshot.data;
                        return ShimmerEffect(
                          enabled: group == null,
                          child: ActionChip(
                            avatar: const Icon(Icons.groups_rounded),
                            label: Text(group?.nameFormatted ?? "Loading..."),
                            onPressed: () => context.router.navigate(ThingsOfGroupRoute(groupId: thing.groupId, group: group)),
                          ),
                        );
                      }),
                  Wrap(
                    spacing: ThemeCustom.spaceHorizontal,
                    runSpacing: ThemeCustom.spaceVertical,
                    children: [
                      thingPropertyChip(context, icon: Icons.timer_rounded, text: DurationHelper.getDurationText(context, thing.durationMin, thing.durationMax)),
                      thingPropertyChip(context, icon: thing.priority < 0.3 ? Icons.local_cafe_rounded : Icons.priority_high_rounded, text: PriorityHelper.getPriorityText(context, thing.priority)),
                    ],
                  )
                ],
              ),
            ),
            const Gap.verticalNewSection(),
            Linkify(
              text: thing.name?.capitalizeFirstLetter() ?? "",
              style: ThemeCustom.textTheme(context).headlineSmall,
              linkStyle: ThemeCustom.textTheme(context).headlineSmall!.copyWith(color: ThemeCustom.colorScheme(context).tertiary),
              onOpen: (link) async => launchUrl(Uri.parse(link.url)),
            ),
            const Gap.verticalNewSection(),
            Linkify(
              text: thing.description?.capitalizeFirstLetter() ?? "",
              style: ThemeCustom.textTheme(context).bodyLarge,
              linkStyle: ThemeCustom.textTheme(context).bodyLarge!.copyWith(color: ThemeCustom.colorScheme(context).tertiary),
              onOpen: (link) async => launchUrl(Uri.parse(link.url)),
            ),
          ],
        ),
        const Gap.verticalNewSection(),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          alignment: WrapAlignment.center,
          runAlignment: WrapAlignment.center,
          spacing: ThemeCustom.spaceSquared,
          runSpacing: ThemeCustom.spaceSquared,
          children: [
            OutlinedButton.icon(
              icon: const Icon(Icons.cancel_rounded),
              onPressed: () => context.router.navigate(RejectionRoute(thing: thing, thingId: thing.id!, groupId: thing.groupId)),
              label: Text(localizedText(context).reject),
            ),
            FilledButton.icon(
              icon: const Icon(Icons.check_circle_rounded),
              onPressed: () => ThingFS.completed(thing: thing),
              label: Text(localizedText(context).done),
            ),
          ],
        )
      ],
    );
  }

  Widget thingPropertyChip(BuildContext context, {required IconData icon, required String text, String? tooltip}) {
    return RawChip(
      tapEnabled: false,
      tooltip: tooltip,
      avatar: Icon(icon, color: ThemeCustom.colorScheme(context).onSecondaryContainer),
      label: Text(text),
      onSelected: (_) {},
      backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
      side: const BorderSide(color: Colors.transparent),
    );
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
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      alignment: WrapAlignment.center,
      runAlignment: WrapAlignment.center,
      children: [
        Text("${localizedText(context).sessionRemainingTime}: "),
        OutlinedButton(onPressed: () {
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
        }, child: Builder(builder: (context) {
          Duration remainingTime = UserFS.getRemainingSessionTime(user: getProvider<LoggedUserProvider>(context, listen: true).user);
          if (remainingTime.inSeconds <= 0) return Text(localizedText(context).select);
          return Text(remainingTime.toStringFormatted());
        })),
      ],
    );
  }
}
