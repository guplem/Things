import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/flutter_essentials/widgets/page_layout.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/module/auth/logged_user_service.dart";
import "package:things/module/group/group_creation.dart";
import "package:things/module/group/groups_list.dart";
import "package:things/module/hub/active_thing/no_active_thing.dart";
import "package:things/module/hub/active_thing/yes_active_thing.dart";
import "package:things/module/hub/session/groups_preference.dart";
import "package:things/module/hub/session/minimum_importance_preference.dart";
import "package:things/module/hub/session/needs_covered.dart";
import "package:things/module/hub/session/session_duration.dart";
import "package:things/module/hub/session/session_schedule.dart";
import "package:things/module/thing/data/thing_fs.dart";
import "package:things/module/thing/data/thing_repository.dart";
import "package:things/module/thing/thing_creation.dart";
import "package:things/module/user/data/user_fs.dart";
import "package:things/module/user/user_icon.dart";
import "package:things/router/app_router.dart";
import "package:things/router/app_router.gr.dart";
import "package:things/theme/app_icons.dart";
import "package:things/theme/theme_custom.dart";

@RoutePage()
class HubPage extends StatefulWidget {
  const HubPage({super.key});

  @override
  State<HubPage> createState() => _HubPageState();
}

class _HubPageState extends State<HubPage> {
  @override
  Widget build(BuildContext context) {
    return PageLayout(
      pageTitle: localizedText(context).appSlogan,
      showBackButton: false, // Hub is the root page, no back button needed
      appBarContents: ValueListenableBuilder(
        valueListenable: ThingRepository().getAllLoaded,
        builder: (BuildContext context, Set<ValueNotifier<ThingFS?>> things, Widget? child) {
          return OutlinedButton.icon(
            icon: const Icon(AppIcons.search),
            onPressed: things.isEmpty
                ? null
                : () {
                    AppRouter().navigate(SearchRoute());
                  },
            label: Text(localizedText(context).search),
          );
        },
      ),
      appBarActions: [
        getProvider<InternetConnectivityProvider>(context, listen: true).isConnected
            ? Tooltip(message: localizedText(context).cloudConnected, child: const Icon(AppIcons.cloudConnected))
            : Tooltip(message: localizedText(context).cloudDisconnected, child: const Icon(AppIcons.cloudDisconnected)),
        Padding(
          padding: ThemeCustom.paddingVertical,
          child: Tooltip(
            message: localizedText(context).settings,
            child: ValueListenableBuilder<UserFS?>(
              valueListenable: LoggedUserService().userNotifier,
              builder: (BuildContext context, UserFS? user, Widget? child) {
                if (user == null) return const SizedBox.shrink();
                return UserIcon(onPressed: () => AppRouter().navigate(const SettingsRoute()), user: user, showTooltip: false);
              },
            ),
          ),
        ),
      ],
      tabs: [
        PageLayoutItem(
          title: localizedText(context).activeThing,
          icon: AppIcons.home,
          bodyBuilder: (context, scrollController) {
            return ValueListenableBuilder<UserFS?>(
              valueListenable: LoggedUserService().userNotifier,
              builder: (BuildContext context, UserFS? user, Widget? child) {
                if (user == null) return const LoadingSpinnerIndicator();
                return Align(
                  alignment: user.activeThingRef == null ? Alignment.center : Alignment.topCenter,
                  child: SingleChildScrollView(
                    controller: scrollController,
                    padding: ThemeCustom.paddingStandard,
                    child: Builder(
                      builder: (context) {
                        if (user.activeThingRef == null) {
                          // The user does not have an active thing right now
                          final ongoingSession = user.getRemainingSessionTime(date: DateTime.now()) > Duration.zero;
                          return NoActiveThing(ongoingSession: ongoingSession);
                        }

                        return YesActiveThing(thingId: user.activeThingRef!.thingId, groupId: user.activeThingRef!.groupId);
                      },
                    ),
                  ),
                );
              },
            );
          },
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => ThingCreation.openInDialog(context, groupOfThing: null),
            label: Text(localizedText(context).newFem(localizedText(context).thing(1))),
            icon: const Icon(AppIcons.add),
          ),
        ),
        PageLayoutItem(
          title: localizedText(context).session,
          icon: AppIcons.session,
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
                    Gap.vertical(),
                    AreaCard(child: SessionDuration()),
                    Gap.vertical(),
                    AreaCard(child: MinimumImportancePreference()),
                    Gap.vertical(),
                    AreaCard(child: NeedsCovered()),
                    Gap.vertical(),
                    AreaCard(child: GroupsPreference()),
                  ],
                ),
              ),
            );
          },
        ),
        PageLayoutItem(
          title: localizedText(context).schedule,
          icon: AppIcons.scheduleList,
          bodyBuilder: (context, scrollController) {
            return SessionSchedule(scrollController: scrollController);
          },
        ),
        PageLayoutItem(
          title: localizedText(context).group(2),
          icon: AppIcons.group,
          bodyBuilder: (context, scrollController) => GroupsList(scrollController),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => GroupCreation.openInDialog(context),
            label: Text(localizedText(context).newMasc(localizedText(context).group(1))),
            icon: const Icon(AppIcons.addCircle),
          ),
        ),
      ],
    );
  }
}
