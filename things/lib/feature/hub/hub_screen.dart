import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "package:things/feature/hub/active_thing/active_thing.dart";
import "package:things/feature/hub/session/covered_needs.dart";
import "package:things/feature/hub/session/groups_preference.dart";
import "package:things/feature/hub/session/session_duration.dart";
import "package:things/feature/hub/session/session_schedule.dart";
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
          Padding(
            padding: ThemeCustom.paddingVertical,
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
            bodyBuilder: (context, scrollController) {
              return Align(
                alignment: Alignment.topCenter,
                child: SingleChildScrollView(
                  controller: scrollController,
                  padding: ThemeCustom.paddingStandard,
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      SessionDuration(),
                      Gap.verticalNewSection(),
                      CoveredNeeds(),
                      Gap.verticalNewSection(),
                      GroupsPreference(),
                    ],
                  ),
                ),
              );
            },
          ),
          PageLayoutItem(
            title: localizedText(context).schedule,
            icon: Icons.view_list_rounded,
            bodyBuilder: (context, scrollController) {
              return SessionSchedule(scrollController: scrollController);
            },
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
}
