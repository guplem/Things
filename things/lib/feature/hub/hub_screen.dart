import "package:cloud_firestore/cloud_firestore.dart";
import "package:flutter/material.dart";
import "package:things/custom_widgets/library.dart";
import "package:things/debug_tools.dart";
import "package:things/feature/group/group_creation.dart";
import "package:things/feature/group/groups_list.dart";
import "package:things/feature/hub/smart_panel.dart";
import "package:things/feature/auth/logged_user_provider.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/feature/thing/thing_creation.dart";
import "package:things/feature/thing/thing_preview.dart";
import "package:things/feature/user/model/user_fs.dart";
import "package:things/feature/user/session_duration.dart";
import "package:things/feature/user/user_icon.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/prioritization_algorithm.dart";
import "package:things/router/app_router.gr.dart";
import "package:auto_route/auto_route.dart";
import "package:things/theme/theme_custom.dart";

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

  List<ThingFS>? schedule;

  @override
  Widget build(BuildContext context) {
    return ScaffoldCustom.scrollable(
      pageTitle: (localizedText(context).appSlogan),
      appBar: AppBar(
        title: Text(localizedText(context).appSlogan),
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
                debugWidget(context),
                SmartPanel(
                  onTabUpdate: (value) => setState(() => selectedTab = value),
                  // onActiveThingUpdate: () => updateSchedule(showSnackBarIfEmpty: false),
                ),
                const Gap.vertical(),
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
                if (selectedTab == 0) ...[
                  Row(children: [
                    TitleSection(localizedText(context).schedule),
                    if (!getProvider<LoggedUserProvider>(context, listen: true).scheduleSet)
                      IconButton(
                        onPressed: () => LoggedUserProvider.instance.updateSchedule(),
                        tooltip: localizedText(context).refresh,
                        icon: const Icon(Icons.refresh_rounded),
                      ),
                  ]),
                  Column(
                    children: (getProvider<LoggedUserProvider>(context, listen: true).schedule)
                        .map((e) => ThingPreview(
                              thing: e,
                              onTap: () => UserFS.updateActiveThing(newThing: e, removeActiveThingIfEqualsGivenThing: false),
                            ))
                        .toList(),
                  ),
                ]
              ],
            ),
          ),
        );
      },
    );
  }

// void updateSchedule({bool showSnackBarIfEmpty = true}) {
//   List<ThingFS> plannedSchedule = PrioritizationAlgorithm.getSchedule();
//
//   // If the plannedSchedule is the same as the schedule, exit
//   if (plannedSchedule.length == (schedule?.length ?? 0)) {
//     bool areDifferent = false;
//     if (schedule != null) {
//       for (int i = 0; i < plannedSchedule.length - 1; i++) {
//         if (plannedSchedule[i] != schedule![i]) {
//           areDifferent = true;
//           break;
//         }
//       }
//     }
//     if (!areDifferent) return;
//   }
//
//   setState(() => schedule = plannedSchedule);
//   if (showSnackBarIfEmpty && plannedSchedule.isEmpty) {
//     final snackBar = SnackBar(
//       behavior: SnackBarBehavior.floating,
//       width: 400.0,
//       content: Text(localizedText(context).noThingToActivateFound),
//       action: SnackBarAction(label: localizedText(context).close, onPressed: () {}),
//     );
//
//     ScaffoldMessenger.of(context).hideCurrentSnackBar();
//     ScaffoldMessenger.of(context).showSnackBar(snackBar);
//   }
// }
}
