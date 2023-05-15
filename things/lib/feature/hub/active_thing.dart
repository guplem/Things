import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "package:things/feature/auth/logged_user_provider.dart";
import "package:things/feature/group/model/group_fs.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/feature/user/model/user_fs.dart";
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
                onTap: thing != null ? () => context.router.push(ThingRoute(thing: thing, thingId: thing.id!, groupId: thing.groupId)) : null,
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
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text("${localizedText(context).sessionRemainingTime}: "),
                  OutlinedButton(
                      onPressed: () {},
                      child: Builder(builder: (context) {
                        Duration remainingTime = UserFS.getRemainingSessionTime(user: getProvider<LoggedUserProvider>(context, listen: true).user);
                        if (remainingTime.inSeconds <= 0) return Text(localizedText(context).selectSomething(""));
                        return Text(remainingTime.toStringFormatted());
                      })),
                ],
              )
            ],
          );
        });
  }

  Widget noActiveThing(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
            child:
                Text(style: TextStyle(color: ThemeCustom.colorScheme(context).onPrimaryContainer), "${localizedText(context).no} ${localizedText(context).active} ${localizedText(context).thing(1)}")),
        const Gap.verticalNewSection(),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: ThemeCustom.spaceHorizontal * 5),
          child: Tooltip(
            message: localizedText(context).getNewActiveThingExplanation,
            child: FilledButton(
              onPressed: () {
                ThingFS selectedThing = (LoggedUserProvider.instance.thingsPrioritized).first;
                UserFS.updateActiveThing(newThing: selectedThing, removeActiveThingIfEqualsGivenThing: false);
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
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Flexible(
              flex: 3,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FutureBuilder<GroupFS?>(
                      future: GroupFS.groupFuture(groupId: thing.groupId),
                      builder: (BuildContext context, AsyncSnapshot<GroupFS?> snapshot) {
                        GroupFS? group = snapshot.data;
                        return ShimmerEffect(
                          enabled: group == null,
                          child: ActionChip(
                            avatar: const Icon(Icons.groups_rounded),
                            label: Text(group?.name?.capitalizeFirstLetter() ?? group?.description?.capitalizeFirstLetter() ?? "Loading..."),
                            onPressed: () => context.router.push(ThingsOfGroupRoute(groupId: thing.groupId, group: group)),
                          ),
                        );
                      }),
                  const Gap.verticalNewSection(),
                  Text(
                    thing.name?.capitalizeFirstLetter() ?? "",
                    style: ThemeCustom.textTheme(context).headlineSmall,
                  ),
                  const Gap.verticalNewSection(),
                  Text(
                    thing.description?.capitalizeFirstLetter() ?? "",
                    style: ThemeCustom.textTheme(context).bodyLarge,
                  ),
                ],
              ),
            ),
            Flexible(
              flex: 1,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  thingPropertyChip(context, icon: Icons.timer_rounded, text: getDurationText(context, thing.durationMin, thing.durationMax)),
                  const Gap.vertical(),
                  thingPropertyChip(context, icon: thing.priority < 0.3 ? Icons.local_cafe_rounded : Icons.priority_high_rounded, text: getPriorityText(context, thing.priority)),
                ],
              ),
            ),
          ],
        ),
        const Gap.verticalNewSection(),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            OutlinedButton.icon(
              icon: const Icon(Icons.cancel_rounded),
              onPressed: () => context.router.push(RejectionRoute(thing: thing, thingId: thing.id!, groupId: thing.groupId)),
              label: Text(localizedText(context).reject),
            ),
            FilledButton.icon(
              icon: const Icon(Icons.check_circle_rounded),
              onPressed: () => ThingFS.completed(thing: thing),
              label: Text(localizedText(context).markAsCompleted),
            ),
          ],
        )
      ],
    );
  }

  static String getPriorityText(BuildContext context, double priority) {
    if (priority == 0) {
      return localizedText(context).optional;
    } else if (priority == 1) {
      return localizedText(context).urgent;
    } else {
      return localizedText(context).mandatory;
    }
  }

  static String getDurationText(BuildContext context, Duration? minDuration, Duration? maxDuration) {
    if (minDuration == null && maxDuration == null) {
      return localizedText(context).noSomethingExist(localizedText(context).duration);
    } else if ((minDuration == null || minDuration.inMinutes == 0) && maxDuration != null) {
      return "${maxDuration.inMinutes} ${localizedText(context).minuteShort(maxDuration.inMinutes)}";
    } else if (maxDuration == null && minDuration != null) {
      return "${localizedText(context).moreThan(minDuration.inMinutes)} ${localizedText(context).minuteShort(minDuration.inMinutes)}";
    } else {
      return "${minDuration!.inMinutes} - ${maxDuration!.inMinutes} ${localizedText(context).minuteShort(maxDuration.inMinutes)}";
    }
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
