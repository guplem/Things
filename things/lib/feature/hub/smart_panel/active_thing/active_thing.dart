import "package:flutter/material.dart";
import "package:things/feature/auth/logged_user_service.dart";
import "package:things/feature/hub/smart_panel/active_thing/helpers/covered_needs.dart";
import "package:things/feature/hub/smart_panel/active_thing/helpers/groups_preference.dart";
import "package:things/feature/hub/smart_panel/active_thing/helpers/session_duration.dart";
import "package:things/feature/hub/smart_panel/active_thing/no_active_thing.dart";
import "package:things/feature/hub/smart_panel/active_thing/yes_active_thing.dart";
import "package:things/feature/thing/data/thing_repository.dart";
import "package:things/feature/thing/data/thing_fs.dart";
import "package:things/feature/user/data/user_fs.dart";
import "package:things/router/app_router.dart";
import "package:things/router/app_router.gr.dart";
import "package:things/theme/theme_custom.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";

class ActiveThing extends StatelessWidget {
  const ActiveThing({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<UserFS?>(
        valueListenable: LoggedUserService().userNotifier,
        builder: (BuildContext context, UserFS? user, Widget? child) {
          if (user == null) return const SizedBox.shrink();

          return StreamBuilder<ThingFS?>(
              stream: ThingRepository().activeThingOfUser(user: user),
              builder: (context, thingSnapshot) {
                ThingFS? thing = thingSnapshot.data;
                return Column(
                  children: [
                    CustomCard(
                      elevation: 0,
                      color: ThemeCustom.colorScheme(context).surface,
                      textColor: ThemeCustom.colorScheme(context).onSurface,
                      onTap: thing != null ? () => AppRouter().navigate(ThingRoute(thingId: thing.id!, groupId: thing.groupId)) : null,
                      child: Builder(builder: (context) {
                        if (thingSnapshot.hasError) {
                          return Text(localizedText(context).somethingWentWrongWith("active thing stream: ${thingSnapshot.error}"));
                        }

                        if (thingSnapshot.connectionState == ConnectionState.waiting && !thingSnapshot.hasData) {
                          return const Center(
                              child: Padding(
                            padding: EdgeInsets.symmetric(vertical: ThemeCustom.spaceVertical * 2),
                            child: LoadingSpinnerIndicator(/*text: localizedText(context).loading("")*/),
                          ));
                        }

                        if (thing == null) {
                          // The user does not have an active thing right now
                          return const NoActiveThing();
                        }

                        if (thing.id == null) {
                          return const Text("How did this happen? A thing without ID is the active one");
                        }

                        // The user does have an active thing now
                        return YesActiveThing(thing: thing);
                      }),
                    ),
                    const Gap.vertical(),
                    CustomCard(
                      elevation: 0,
                      color: ThemeCustom.colorScheme(context).surface,
                      textColor: ThemeCustom.colorScheme(context).onSurface,
                      child: const Column(children: [
                        SessionDuration(),
                        Gap.verticalNewSection(),
                        GroupsPreference(),
                        Gap.verticalNewSection(),
                        CoveredNeeds(),
                      ]),
                    )
                  ],
                );
              });
        });
  }
}
