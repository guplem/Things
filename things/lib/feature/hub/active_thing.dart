import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "package:things/RFPS.dart";
import "package:things/feature/auth/logged_user_provider.dart";
import "package:things/feature/group/model/group_fs.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/feature/user/model/user_fs.dart";
import "package:things/router/app_router.gr.dart";
import "package:things/theme/theme.dart";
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
          return CustomCard(
            elevation: 0,
            color: ThemeCustom.colorScheme(context).primaryContainer,
            textColor: ThemeCustom.colorScheme(context).onPrimaryContainer,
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

              return Column(
                children: [
                  Center(
                    child:
                        Text(style: TextStyle(color: ThemeCustom.colorScheme(context).onPrimaryContainer), "${localizedText(context).active} ${localizedText(context).thing(1)}: ${thing.name ?? ""}"),
                  ),
                  const Gap.vertical(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [TextButton(onPressed: () => context.router.push(RejectionRoute(thing: thing, thingId: thing.id!, groupId: thing.groupId)), child: Text(localizedText(context).reject))],
                  )
                ],
              );
            }),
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
        const SizedBox(height: 8),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: MediaQuery.of(context).size.width * 0.1),
          child: FilledButton(
            onPressed: () async {
              ThingFS selectedThing = (await RFPS.getSortedThings()).first;
              UserFS.updateActiveThing(newThing: selectedThing, removeActiveThingIfEqualsGivenThing: false);
            },
            child: Text(localizedText(context).getARandom(localizedText(context).thing(1))),
          ),
        ),
      ],
    );
  }

  // TODO: REMOVE STATIC FROM METHOD
  static Widget yesActiveThing(BuildContext context, ThingFS thing) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          flex: 3,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                thing.name?.capitalizeFirstLetter() ?? "",
                style: ThemeCustom.textTheme(context).headlineSmall,
              ),
              const Gap.vertical(),
              FutureBuilder<GroupFS?>(
                  future: GroupFS.groupFuture(groupId: thing.groupId),
                  builder: (BuildContext context, AsyncSnapshot<GroupFS?> snapshot) {
                    GroupFS? group = snapshot.data;
                    return ShimmerEffect(
                      enabled: group == null,
                      child: ActionChip(
                        label: Text(group?.name?.capitalizeFirstLetter() ?? group?.description?.capitalizeFirstLetter() ?? "Loading..."),
                        onPressed: () => context.router.push(ThingsOfGroupRoute(groupId: thing.groupId, group: group)),
                      ),
                    );
                  }),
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              FilledCard(child: Column(mainAxisSize: MainAxisSize.min, children: [Text(getPriorityText(context, thing.priority))])),
              FilledCard(child: Column(mainAxisSize: MainAxisSize.min, children: [Text(getDurationText(context, thing.durationMin, thing.durationMax))])),
              const Gap.verticalNewSection(),
              TextButton.icon(
                icon: const Icon(Icons.cancel_rounded),
                onPressed: () => context.router.push(RejectionRoute(thing: thing, thingId: thing.id!, groupId: thing.groupId)),
                label: Text(localizedText(context).reject),
              )
            ],
          ),
        ),
      ],
    );
  }

  static String getPriorityText(BuildContext context, double priority) {
    if (priority == 0) {
      return localizedText(context).optional;
    } else if (priority == 1) {
      return localizedText(context).urgent;
    } else {
      return localizedText(context).optional;
    }
  }

  static String getDurationText(BuildContext context, Duration? minDuration, Duration? maxDuration) {
    if (minDuration == null && maxDuration == null) {
      return localizedText(context).noSomethingExist(localizedText(context).duration);
    } else if (minDuration == null && maxDuration != null) {
      return localizedText(context).lessThan(maxDuration.inMinutes)+localizedText(context).minuteShort(maxDuration.inMinutes);
    } else if (maxDuration == null && minDuration != null) {
      return localizedText(context).moreThan(minDuration.inMinutes)+localizedText(context).minuteShort(minDuration.inMinutes);
    } else {
      return localizedText(context).between(maxDuration!.inMinutes, minDuration!.inMinutes)+localizedText(context).minuteShort(maxDuration.inMinutes);
    }
  }
}
