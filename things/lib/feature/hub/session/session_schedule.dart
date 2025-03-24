import "package:flutter/material.dart";
import "package:things/feature/auth/logged_user_service.dart";
import "package:things/feature/thing/data/thing_fs.dart";
import "package:things/feature/thing/thing_preview.dart";
import "package:things/feature/user/data/user_fs.dart";
import "package:things/feature/user/data/user_repository.dart";
import "package:things/global/widgets/texts/title_section.dart";
import "package:things/l10n/wrapper.dart";
import "package:uuid/uuid.dart";

class SessionSchedule extends StatelessWidget {
  const SessionSchedule({
    super.key,
    required this.scrollController,
  });

  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<UserFS?>(
      valueListenable: LoggedUserService().userNotifier,
      builder: (BuildContext context, UserFS? user, Widget? child) {
        if (user == null) return const SizedBox.shrink();
        bool sessionOngoing = user.remainingAvailableTime().inSeconds > 0;

        if (!sessionOngoing) return Text(localizedText(context).noSessionOngoing);

        return ValueListenableBuilder<List<ThingFS>>(
          valueListenable: LoggedUserService().scheduleNotifier,
          builder: (BuildContext context, List<ThingFS> schedule, Widget? child) {
            Map<String, int> appearanceCount = {};

            // Create list of widgets for the ListView
            List<Widget> items = [];

            // Add header if needed
            if ((sessionOngoing && schedule.isEmpty) || schedule.isNotEmpty) {
              items.add(
                Row(
                  children: [
                    TitleSection(
                      localizedText(context).schedule,
                    ),
                    if (sessionOngoing)
                      IconButton(
                        onPressed: () => LoggedUserService().updateSchedule(user: user),
                        tooltip: localizedText(context).refresh,
                        icon: const Icon(Icons.refresh_rounded),
                      ),
                  ],
                ),
              );
            }

            // Add things to the list
            items.addAll(schedule.map((ThingFS thing) {
              appearanceCount[thing.id!] = appearanceCount[thing.id!] == null ? 1 : appearanceCount[thing.id]! + 1;
              String keySuffix = appearanceCount[thing.id] == 1 ? "" : "-${appearanceCount[thing.id]}";
              return ThingPreview(
                key: ValueKey(thing.id == null ? const Uuid().v4() : "${thing.id}$keySuffix"),
                thingId: thing.id!,
                onTap: () => UserRepository().updateActiveThing(newThing: thing, removeActiveThingIfEqualsGivenThing: false),
              );
            }).toList());

            return ListView(
              controller: scrollController,
              children: items,
            );
          },
        );
      },
    );
  }
}
