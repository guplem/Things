import "package:flutter/material.dart";
import "package:things/flutter_essentials/widgets/gap.dart";
import "package:things/global/widgets/texts/title_section.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/module/auth/logged_user_service.dart";
import "package:things/module/prioritization_algorithm.dart";
import "package:things/module/thing/data/thing_fs.dart";
import "package:things/module/thing/thing_preview.dart";
import "package:things/module/user/data/user_fs.dart";
import "package:things/module/user/data/user_repository.dart";
import "package:things/router/app_router.dart";
import "package:things/theme/app_icons.dart";
import "package:things/theme/theme_custom.dart";
import "package:uuid/uuid.dart";

class SessionSchedule extends StatelessWidget {
  const SessionSchedule({super.key, required this.scrollController});

  final ScrollController scrollController;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<UserFS?>(
      valueListenable: LoggedUserService().userNotifier,
      builder: (BuildContext context, UserFS? user, Widget? child) {
        if (user == null) return const SizedBox.shrink();
        bool sessionOngoing = user.getRemainingSessionTime().inSeconds > 0;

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
                    TitleSection(localizedText(context).sessionPlan, padded: false),
                    if (sessionOngoing)
                      IconButton(
                        onPressed: () async {
                          LoggedUserService().updateSchedule(user: user);
                          final ThingFS? recommended = PrioritizationAlgorithm.getBest();
                          final String? currentActiveId = user.activeThing;
                          if (recommended != null && currentActiveId != null && recommended.id != currentActiveId) {
                            if (!context.mounted) return;
                            final bool? switchThing = await showDialog<bool>(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: Text(localizedText(context).newActiveThingRecommended),
                                content: Text(localizedText(context).newActiveThingRecommendedDescription),
                                actions: [
                                  TextButton(
                                    onPressed: () => AppRouter().maybePop(false),
                                    child: Text(localizedText(context).cancel),
                                  ),
                                  FilledButton(
                                    onPressed: () => AppRouter().maybePop(true),
                                    child: Text(localizedText(context).switchToSomething(recommended.nameFormatted)),
                                  ),
                                ],
                              ),
                            );
                            if (switchThing == true) {
                              UserRepository().updateActiveThing(newThing: recommended, removeActiveThingIfEqualsGivenThing: false);
                            }
                          }
                        },
                        tooltip: localizedText(context).refresh,
                        icon: const Icon(AppIcons.refresh),
                      ),
                  ],
                ),
              );
            }

            items.add(Text(localizedText(context).sessionPlanDescription, style: Theme.of(context).textTheme.bodyMedium));
            items.add(const Gap.verticalNewSection());

            // Add things to the list
            items.addAll(
              schedule.map((ThingFS thing) {
                appearanceCount[thing.id!] = appearanceCount[thing.id!] == null ? 1 : appearanceCount[thing.id]! + 1;
                String keySuffix = appearanceCount[thing.id] == 1 ? "" : "-${appearanceCount[thing.id]}";
                return ThingPreview(key: ValueKey(thing.id == null ? const Uuid().v4() : "${thing.id}$keySuffix"), thingId: thing.id!);
              }).toList(),
            );

            return ListView(controller: scrollController, padding: ThemeCustom.paddingStandard, children: items);
          },
        );
      },
    );
  }
}
