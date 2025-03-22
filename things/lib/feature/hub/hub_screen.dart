import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "package:things/feature/hub/active_thing/active_thing.dart";
import "package:things/feature/hub/session/covered_needs.dart";
import "package:things/feature/hub/session/groups_preference.dart";
import "package:things/feature/hub/session/session_duration.dart";
import "package:things/flutter_essentials/widgets/page_layout.dart";
import "package:things/feature/auth/logged_user_service.dart";
import "package:things/feature/group/group_creation.dart";
import "package:things/feature/group/groups_list.dart";
import "package:things/feature/thing/data/thing_fs.dart";
import "package:things/feature/thing/data/thing_repository.dart";
import "package:things/feature/thing/thing_creation.dart";
import "package:things/feature/user/data/user_fs.dart";
import "package:things/feature/user/user_icon.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/router/app_router.dart";
import "package:things/router/app_router.gr.dart";
import "package:things/theme/theme_custom.dart";

@RoutePage()
class HubScreen extends StatefulWidget {
  const HubScreen({super.key});

  @override
  State<HubScreen> createState() => _HubScreenState();
}

class _HubScreenState extends State<HubScreen> {
  @override
  Widget build(BuildContext context) {
    return PageLayout(
        pageTitle: localizedText(context).appSlogan,
        appBarContents: ValueListenableBuilder(
          valueListenable: ThingRepository().getAllLoaded,
          builder: (BuildContext context, Set<ValueNotifier<ThingFS?>> things, Widget? child) {
            return OutlinedButton.icon(
                icon: const Icon(Icons.search_rounded),
                onPressed: things.isEmpty
                    ? null
                    : () {
                        AppRouter().navigate(SearchRoute());
                      },
                label: Text(localizedText(context).search));
          },
        ),
        appBarActions: [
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
          Padding(
            padding: const EdgeInsets.all(ThemeCustom.spaceVertical),
            child: Tooltip(
              message: localizedText(context).settings,
              child: ValueListenableBuilder<UserFS?>(
                  valueListenable: LoggedUserService().userNotifier,
                  builder: (BuildContext context, UserFS? user, Widget? child) {
                    if (user == null) return const SizedBox.shrink();
                    return UserIcon(
                      onPressed: () => AppRouter().navigate(const SettingsRoute()),
                      user: user,
                      showTooltip: false,
                    );
                  }),
            ),
          )
        ],
        tabs: [
          PageLayoutItem(
            title: localizedText(context).activeThing,
            icon: Icons.home_rounded,
            bodyBuilder: (context, scrollController) => ActiveThing(),
            floatingActionButton: FloatingActionButton.extended(
              onPressed: () => ThingCreation.openInDialog(context, groupOfThing: null),
              label: Text(localizedText(context).newFem(localizedText(context).thing(1))),
              icon: const Icon(Icons.add_rounded),
            ),
          ),
          PageLayoutItem(
            title: localizedText(context).session,
            icon: Icons.schedule_rounded,
            bodyBuilder: (context, scrollController) => const Column(children: [
              SessionDuration(),
              Gap.verticalNewSection(),
              GroupsPreference(),
              Gap.verticalNewSection(),
              CoveredNeeds(),
            ]),
          ),
          PageLayoutItem(
            title: localizedText(context).group(2),
            icon: Icons.sticky_note_2_rounded,
            bodyBuilder: (context, scrollController) => GroupsList(scrollController),
            floatingActionButton: FloatingActionButton.extended(
              onPressed: () => GroupCreation.openInDialog(context),
              label: Text(localizedText(context).newMasc(localizedText(context).group(1))),
              icon: const Icon(Icons.add_circle_rounded),
            ),
          ),
        ],
        navigationButtons: [
          if (LoggedUserService().userNotifier.value?.hasAdminAccess() ?? false)
            NavigationItem(
              icon: Icons.fact_check_rounded,
              label: localizedText(context).need(2),
              onPressed: () => AppRouter().navigate(const NeedsRoute()),
            ),
        ]);
  }

  // OLD CODE
  // int selectedTab = 0;
  // Widget oldBuild(BuildContext context) {
  //   return ScaffoldCustom.scrollable(
  //     pageTitle: (localizedText(context).appSlogan),
  //     appBar: AppBar(
  //       title: ValueListenableBuilder<Set<ValueNotifier<ThingFS>>>(
  //         valueListenable: ThingRepository().getAllLoaded,
  //         builder: (BuildContext context, Set<ValueNotifier<ThingFS>> things, Widget? child) {
  //           return OutlinedButton.icon(
  //               icon: const Icon(Icons.search_rounded),
  //               onPressed: things.isEmpty
  //                   ? null
  //                   : () {
  //                       AppRouter().navigate(const SearchRoute());
  //                     },
  //               label: Text(localizedText(context).search));
  //         },
  //       ),
  //       // Text(localizedText(context).appSlogan),
  //       actions: [
  //         getProvider<InternetConnectivityProvider>(context, listen: true).isConnected
  //             ? Tooltip(
  //                 message: localizedText(context).cloudConnected,
  //                 child: const Icon(
  //                   Icons.cloud_done_rounded,
  //                 ))
  //             : Tooltip(
  //                 message: localizedText(context).cloudDisconnected,
  //                 child: const Icon(
  //                   Icons.cloud_off_rounded,
  //                 )),
  //         const Gap.horizontal(),
  //         if (LoggedUserService().userNotifier.value?.hasAdminAccess() ?? false)
  //           IconButton(
  //             onPressed: () => AppRouter().navigate(const NeedsRoute()),
  //             icon: const Icon(Icons.fact_check_rounded),
  //             tooltip: localizedText(context).need(2),
  //           ),
  //         const Gap.horizontal(),
  //         // IconButton(onPressed: () => AppRouter().navigate(const SettingsRoute()), icon: const Icon(Icons.settings_rounded))
  //         Padding(
  //           padding: const EdgeInsets.all(ThemeCustom.spaceVertical),
  //           child: Tooltip(
  //             message: localizedText(context).settings,
  //             child: ValueListenableBuilder<UserFS?>(
  //                 valueListenable: LoggedUserService().userNotifier,
  //                 builder: (BuildContext context, UserFS? user, Widget? child) {
  //                   if (user == null) return const SizedBox.shrink();
  //                   return UserIcon(
  //                     onPressed: () => AppRouter().navigate(const SettingsRoute()),
  //                     user: user,
  //                     showTooltip: false,
  //                   );
  //                 }),
  //           ),
  //         )
  //       ],
  //     ),
  //     floatingActionButton: FloatingActionButton.extended(
  //       onPressed: () => ThingCreation.openInDialog(context, groupOfThing: null),
  //       label: Text(localizedText(context).newFem(localizedText(context).thing(1))),
  //       icon: const Icon(Icons.add_rounded),
  //     ),
  //     bodyBuilder: (BuildContext context, ScrollController scrollController) {
  //       return SingleChildScrollView(
  //         controller: scrollController,
  //         child: SmartPaddingCenterColumn(
  //           child: Column(
  //             crossAxisAlignment: CrossAxisAlignment.start,
  //             children: [
  //               const Gap.vertical(),
  //               SmartPanel(
  //                 onTabUpdate: (value) => setState(() => selectedTab = value),
  //               ),
  //               const Gap.vertical(),

  //               // GROUPS
  //               if (selectedTab == 1) ...[
  //                 Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
  //                   TitleSection(localizedText(context).group(2)),
  //                   IconButton(
  //                     onPressed: () => GroupCreation.openInDialog(context),
  //                     tooltip: localizedText(context).newMasc(localizedText(context).group(1)),
  //                     icon: const Icon(Icons.add_circle_rounded),
  //                   ),
  //                 ]),
  //                 const GroupsList(),
  //               ],

  //               // SCHEDULE
  //               if (selectedTab == 0) ...<Widget>[
  //                 ValueListenableBuilder<UserFS?>(
  //                   valueListenable: LoggedUserService().userNotifier,
  //                   builder: (BuildContext context, UserFS? user, Widget? child) {
  //                     if (user == null) return const SizedBox.shrink();
  //                     bool sessionOngoing = user.remainingAvailableTime().inSeconds > 0;
  //                     return ValueListenableBuilder<List<ThingFS>>(
  //                         valueListenable: LoggedUserService().scheduleNotifier,
  //                         builder: (BuildContext context, List<ThingFS> schedule, Widget? child) {
  //                           return Row(children: [
  //                             if ((sessionOngoing && schedule.isEmpty) || schedule.isNotEmpty)
  //                               TitleSection(
  //                                 localizedText(context).schedule,
  //                               ),
  //                             if (sessionOngoing)
  //                               IconButton(
  //                                 onPressed: () => LoggedUserService().updateSchedule(user: user),
  //                                 tooltip: localizedText(context).refresh,
  //                                 icon: const Icon(Icons.refresh_rounded),
  //                               ),
  //                           ]);
  //                         });
  //                   },
  //                 ),
  //                 ValueListenableBuilder<List<ThingFS>>(
  //                   valueListenable: LoggedUserService().scheduleNotifier,
  //                   builder: (BuildContext context, List<ThingFS> schedule, Widget? child) {
  //                     Map<String, int> appearanceCount = {};
  //                     return Column(
  //                       children: schedule.map((ThingFS thing) {
  //                         appearanceCount[thing.id!] = appearanceCount[thing.id!] == null ? 1 : appearanceCount[thing.id]! + 1;
  //                         String keySuffix = appearanceCount[thing.id] == 1 ? "" : "-${appearanceCount[thing.id]}";
  //                         return ThingPreview(
  //                           key: ValueKey(thing.id == null ? const Uuid().v4() : "${thing.id}$keySuffix"),
  //                           thingId: thing.id!,
  //                           onTap: () => UserRepository().updateActiveThing(newThing: thing, removeActiveThingIfEqualsGivenThing: false),
  //                         );
  //                       }).toList(),
  //                     );
  //                   },
  //                 ),
  //               ]
  //             ],
  //           ),
  //         ),
  //       );
  //     },
  //   );
  // }
}
