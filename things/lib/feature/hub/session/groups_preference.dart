import "package:flutter/material.dart";
import "package:things/feature/auth/logged_user_service.dart";
import "package:things/feature/group/data/group_fs.dart";
import "package:things/feature/group/data/group_repository.dart";
import "package:things/feature/user/data/user_fs.dart";
import "package:things/feature/user/data/user_repository.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/feature/prioritization_algorithm.dart";
import "package:things/theme/theme_custom.dart";

class GroupsPreference extends StatefulWidget {
  const GroupsPreference({super.key});

  @override
  State<GroupsPreference> createState() => _GroupsPreferenceState();
}

class _GroupsPreferenceState extends State<GroupsPreference> {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: ThemeCustom.spaceVertical),
          child: Text(
            localizedText(context).preferredGroups(2),
            style: ThemeCustom.textTheme(context).titleLarge,
          ),
        ),
        ValueListenableBuilder<Set<ValueNotifier<GroupFS?>>>(
          valueListenable: GroupRepository().getAllLoaded,
          builder: (BuildContext context, Set<ValueNotifier<GroupFS?>> groups, Widget? child) {
            return ValueListenableBuilder<UserFS?>(
              valueListenable: LoggedUserService().userNotifier,
              builder: (BuildContext context, UserFS? user, Widget? child) {
                return Wrap(
                  spacing: ThemeCustom.spaceHorizontal * 0.5,
                  runSpacing: ThemeCustom.spaceVertical * 0.5,
                  children: groupsWidgets(groups, user!.avoidedGroups),
                );
              },
            );
          },
        ),
      ],
    );
  }

  List<Widget> groupsWidgets(Set<ValueNotifier<GroupFS?>> groupNotifiers, Set<String> avoidedGroupsIds) {
    List<ValueNotifier<GroupFS?>> groupNotifiersSorted = groupNotifiers.toList()..sort((a, b) => a.value?.nameFormatted.compareTo(b.value?.nameFormatted ?? "") ?? 0);

    return groupNotifiersSorted.map((groupNotifier) {
      return ValueListenableBuilder<GroupFS?>(
          valueListenable: groupNotifier,
          builder: (context, group, child) {
            return FilterChip(
              selected: !avoidedGroupsIds.contains(group?.id),
              label: Text(group?.nameFormatted ?? ""),
              onSelected: (bool state) {
                if (group == null) return;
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
