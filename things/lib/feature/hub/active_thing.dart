import "dart:async";

import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "package:flutter_linkify/flutter_linkify.dart";
import "package:intl/intl.dart";
import "package:things/feature/auth/logged_user_provider.dart";
import "package:things/feature/duration/duration_editor.dart";
import "package:things/feature/duration/duration_helper.dart";
import "package:things/feature/group/model/group_fs.dart";
import "package:things/feature/priority/priority_helper.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/feature/thing/thing_helper.dart";
import "package:things/feature/user/model/user_fs.dart";
import "package:things/feature/user/session_duration.dart";
import "package:things/prioritization_algorithm.dart";
import "package:things/router/app_router.gr.dart";
import "package:things/theme/theme_custom.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:url_launcher/url_launcher.dart";

class ActiveThing extends StatelessWidget {
  const ActiveThing({Key? key, required this.onActiveThingUpdate}) : super(key: key);

  final Function() onActiveThingUpdate;

  bool isActiveThingOld(ThingFS thing) {
    Duration timeSinceStart = DateTime.now().difference(LoggedUserProvider.instance.user.activeThingSetDate ?? DateTime.now());
    return timeSinceStart > (thing.durationMax * 1.5);
  }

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
    UserFS quickUser = LoggedUserProvider.instance.user.copyWith(sessionStart: DateTime.now(), sessionDuration: Duration(minutes: DurationEditor.minDurations[1]));
    int quickThings = PrioritizationAlgorithm.getThingsToDo(user: quickUser, includeOnlyThoseThatCanBeDoneAtGivenDate: true).length;

    return SizedBox(
      width: double.infinity,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Tooltip(
            message: localizedText(context).getNewActiveThingExplanation,
            child: FilledButton(
              onPressed: () {
                PrioritizationAlgorithm.updateActiveThing(context);
                onActiveThingUpdate();
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: ThemeCustom.spaceHorizontal * 3),
                child: Text(localizedText(context).getNewActiveThing),
              ),
            ),
          ),
          if (quickThings > 0) const Gap.vertical(),
          if (quickThings > 0)
            Tooltip(
              message: localizedText(context).quickThingExplanation,
              child: TextButton.icon(
                label: Text(localizedText(context).quickThing),
                icon: const Icon(Icons.bolt_rounded),
                onPressed: () {
                  PrioritizationAlgorithm.updateActiveThing(context, user: quickUser);
                  onActiveThingUpdate();
                },
              ),
            )
        ],
      ),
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
                      thingPropertyChip(context, icon: Icons.timer_rounded, text: getDurationText(context, thing.durationMin, thing.durationMax)),
                      thingPropertyChip(context, icon: thing.priority < 0.3 ? Icons.local_cafe_rounded : Icons.priority_high_rounded, text: getPriorityText(context, thing.priority)),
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
        if (thing.deadline != null) Text("${localizedText(context).deadline}: ${DateFormat.yMMMMd().add_Hm().format(thing.deadline!)}"),
        if (thing.deadline != null) const Gap.vertical(),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          alignment: WrapAlignment.center,
          runAlignment: WrapAlignment.center,
          spacing: ThemeCustom.spaceSquared,
          runSpacing: ThemeCustom.spaceSquared,
          children: [
            OutlinedButton.icon(
              icon: const Icon(Icons.cancel_rounded),
              onPressed: () => rejectIntent(thing, context),
              label: Text(localizedText(context).reject),
            ),
            FilledButton.icon(
              icon: const Icon(Icons.check_circle_rounded),
              onPressed: () {
                ThingFS.completed(thing: thing);
                // Give time to ensure thee thing has been saved
                Future.delayed(const Duration(seconds: 1)).then((value) => onActiveThingUpdate());
              },
              label: Text(localizedText(context).done),
            ),
          ],
        )
      ],
    );
  }

  void rejectIntent(ThingFS thing, BuildContext context) async {
    bool continueRejection = true;
    if (isActiveThingOld(thing)) {
      continueRejection = await showDialog(
          context: context,
          builder: (context) {
            return AlertDialog(
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(localizedText(context).thingHasBeenSetAsActiveLongTimeAgoExplanation),
                  const Gap.vertical(),
                  Text(localizedText(context).rejectConfirmationVersusUpdateThing),
                ],
              ),
              actions: [
                OutlinedButton.icon(
                  icon: const Icon(Icons.cancel_rounded),
                  onPressed: () => context.router.pop(true),
                  label: Text(localizedText(context).reject),
                ),
                Tooltip(
                  message: localizedText(context).getNewThingToDoTooltip,
                  child: FilledButton.icon(
                    icon: const Icon(Icons.change_circle_rounded),
                    onPressed: () => context.router.pop(false),
                    label: Text(localizedText(context).update),
                  ),
                )
              ],
            );
          });
    }
    if (continueRejection) {
      context.router.navigate(RejectionRoute(thing: thing, thingId: thing.id!, groupId: thing.groupId)).then((value) {
        // It should be checked if the thing has been rejected or not, but since RejectionScreen can not return a value on pop (because it uses PopUntil) we just have to assume the thing has been rejected
        return onActiveThingUpdate();
      });
    } else {
      onActiveThingUpdate();
      PrioritizationAlgorithm.updateActiveThing(context);
    }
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
