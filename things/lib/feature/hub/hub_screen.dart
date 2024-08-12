import "package:cloud_firestore/cloud_firestore.dart";
import "package:flutter/material.dart";
import "package:things/custom_widgets/library.dart";
import "package:things/feature/group/group_creation.dart";
import "package:things/feature/group/groups_list.dart";
import "package:things/feature/hub/smart_panel/smart_panel.dart";
import "package:things/feature/auth/logged_user_provider.dart";
import "package:things/feature/search/section/model/section_fs.dart";
import "package:things/feature/thing/data/thing_fs.dart";
import "package:things/feature/thing/thing_creation.dart";
import "package:things/feature/thing/thing_preview.dart";
import "package:things/feature/user/data/user_repository.dart";
import "package:things/feature/user/data/user_fs.dart";
import "package:things/feature/user/user_icon.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/router/app_router.gr.dart";
import "package:auto_route/auto_route.dart";
import "package:things/theme/theme_custom.dart";
import "package:uuid/uuid.dart";

@RoutePage()
class HubScreen extends StatefulWidget {
  const HubScreen({Key? key}) : super(key: key);

  @override
  State<HubScreen> createState() => _HubScreenState();
}

class _HubScreenState extends State<HubScreen> {
  final CollectionReference usersCollection = FirebaseFirestore.instance.collection("users").withConverter<UserFS>(
        fromFirestore: (snapshot, _) => UserFS.fromJson(snapshot.data()!),
        toFirestore: (dataObj, _) => dataObj.toJson(),
      );

  int selectedTab = 0;

  @override
  Widget build(BuildContext context) {
    return ScaffoldCustom.scrollable(
      pageTitle: (localizedText(context).appSlogan),
      appBar: AppBar(
        title: OutlinedButton.icon(
            icon: const Icon(Icons.search_rounded),
            onPressed: () {
              Set<SectionFS> sections = SectionFS.defaultSections(context);
              context.router.navigate(SearchRoute(sections: sections));
            },
            label: Text(localizedText(context).search)),
        // Text(localizedText(context).appSlogan),
        actions: [
          getProvider<InternetConnectivityProvider>(context, listen: true).isConnected
              ? Tooltip(
                  message: localizedText(context).cloudConnected,
                  child: const Icon(
                    Icons.cloud_done_rounded,
                  ))
              : Tooltip(
                  message: localizedText(context).cloudDisconnected,
                  child: const Icon(
                    Icons.cloud_off_rounded,
                  )),
          const Gap.horizontal(),
          // IconButton(onPressed: () => context.router.navigate(const SettingsRoute()), icon: const Icon(Icons.settings_rounded))
          Padding(
            padding: const EdgeInsets.all(ThemeCustom.spaceVertical),
            child: Tooltip(
              message: localizedText(context).settings,
              child: UserIcon(
                onPressed: () => context.router.navigate(const SettingsRoute()),
                user: getProvider<LoggedUserProvider>(context, listen: true).user,
                showTooltip: false,
              ),
            ),
          )
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => ThingCreation.openInDialog(context, groupOfThing: null),
        label: Text(localizedText(context).newFem(localizedText(context).thing(1))),
        icon: const Icon(Icons.add_rounded),
      ),
      bodyBuilder: (BuildContext context, ScrollController scrollController) {
        return SingleChildScrollView(
          controller: scrollController,
          child: SmartPaddingCenterColumn(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Gap.vertical(),
                SmartPanel(
                  onTabUpdate: (value) => setState(() => selectedTab = value),
                ),
                const Gap.vertical(),

                // GROUPS
                if (selectedTab == 1) ...[
                  Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                    TitleSection(localizedText(context).group(2)),
                    IconButton(
                      onPressed: () => GroupCreation.openInDialog(context),
                      tooltip: localizedText(context).newMasc(localizedText(context).group(1)),
                      icon: const Icon(Icons.add_circle_rounded),
                    ),
                  ]),
                  const GroupsList(),
                ],

                // SCHEDULE
                if (selectedTab == 0) ...<Widget>[
                  Builder(builder: (context) {
                    bool sessionOngoing = getProvider<LoggedUserProvider>(context, listen: true).user.remainingAvailableTime().inSeconds > 0;
                    bool scheduleSet = getProvider<LoggedUserProvider>(context, listen: true).scheduleSet;
                    return Row(children: [
                      if ((sessionOngoing && !scheduleSet) || getProvider<LoggedUserProvider>(context, listen: true).schedule.isNotEmpty)
                        TitleSection(
                          localizedText(context).schedule,
                        ),
                      if (sessionOngoing)
                        IconButton(
                          onPressed: () => LoggedUserProvider.instance.updateSchedule(user: LoggedUserProvider.instance.user),
                          tooltip: localizedText(context).refresh,
                          icon: const Icon(Icons.refresh_rounded),
                        ),
                    ]);
                  }),
                  Builder(builder: (context) {
                    List<ThingFS> scheduledThings = getProvider<LoggedUserProvider>(context, listen: true).schedule;
                    Map<String, int> appearanceCount = {};
                    return Column(
                      children: scheduledThings.map((ThingFS thing) {
                        appearanceCount[thing.id!] = appearanceCount[thing.id!] == null ? 1 : appearanceCount[thing.id]! + 1;
                        String keySuffix = appearanceCount[thing.id] == 1 ? "" : "-${appearanceCount[thing.id]}";
                        return ThingPreview(
                          key: ValueKey(thing.id == null ? const Uuid().v4() : "${thing.id}$keySuffix"),
                          thing: thing,
                          onTap: () => UserRepository().updateActiveThing(newThing: thing, removeActiveThingIfEqualsGivenThing: false),
                        );
                      }).toList(),
                    );
                  }),
                ]
              ],
            ),
          ),
        );
      },
    );
  }
}
