import "package:flutter/material.dart";
import "package:things/feature/auth/logged_user_service.dart";
import "package:things/feature/group/data/group_fs.dart";
import "package:things/feature/group/data/group_repository.dart";
import "package:things/feature/user/data/user_fs.dart";
import "package:things/feature/user/data/user_repository.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/prioritization_algorithm.dart";
import "package:things/theme/theme_custom.dart";

class GroupsPreference extends StatefulWidget {
  const GroupsPreference({super.key});

  @override
  State<GroupsPreference> createState() => _GroupsPreferenceState();
}

class _GroupsPreferenceState extends State<GroupsPreference> {
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Set<ValueNotifier<GroupFS>>>(
        valueListenable: GroupRepository().dataNotifiers,
        builder: (BuildContext context, Set<ValueNotifier<GroupFS>> groups, Widget? child) {
          Debug.log("Building groups preference");
          return ValueListenableBuilder<UserFS?>(
              valueListenable: LoggedUserService().userNotifier,
              builder: (BuildContext context, UserFS? user, Widget? child) {
                return Wrap(
                  spacing: ThemeCustom.spaceHorizontal,
                  runSpacing: ThemeCustom.spaceVertical,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  alignment: WrapAlignment.center,
                  runAlignment: WrapAlignment.center,
                  children: [
                    Text("${localizedText(context).preferredGroups(2)}:"),
                    ...groupsWidgets(groups, user!.avoidedGroups),
                  ],
                );
              });
        });
  }

  List<Widget> groupsWidgets(Set<ValueNotifier<GroupFS>> groupNotifiers, Set<String> avoidedGroupsIds) {
    List<ValueNotifier<GroupFS>> groupNotifiersSorted = groupNotifiers.toList()..sort((a, b) => a.value.nameFormatted.compareTo(b.value.nameFormatted));

    return groupNotifiersSorted.map((groupNotifier) {
      return ValueListenableBuilder<GroupFS>(
          valueListenable: groupNotifier,
          builder: (context, group, child) {
            Debug.log("Building group: ${group.nameFormatted}");
            return FilterChip(
              selected: !avoidedGroupsIds.contains(group.id),
              label: Text(group.nameFormatted),
              onSelected: (bool state) {
                // Update in database
                UserRepository().updateGroupPreference(groupId: group.id!, isPreferred: state);

                // Ask in the user if want to change the active thing if the group of the active thing is being avoided or a new group is being added
                if (state == true || LoggedUserService().userNotifier.value!.activeThingGroup == group.id) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text(localizedText(context).doYouWantToGetANewActiveThing),
                    duration: const Duration(seconds: 5),
                    action: SnackBarAction(
                      label: localizedText(context).yes,
                      onPressed: () {
                        PrioritizationAlgorithm.updateActiveThing(context);
                        ScaffoldMessenger.of(context).hideCurrentSnackBar();
                      },
                    ),
                    showCloseIcon: true,
                  ));
                }
              },
            );
          });
    }).toList();
  }
}
