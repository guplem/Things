import "package:flutter/material.dart";
import "package:things/feature/auth/logged_user_provider.dart";
import "package:things/feature/group/data/group_fs.dart";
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
    return Wrap(
      spacing: ThemeCustom.spaceHorizontal,
      runSpacing: ThemeCustom.spaceVertical,
      crossAxisAlignment: WrapCrossAlignment.center,
      alignment: WrapAlignment.center,
      runAlignment: WrapAlignment.center,
      children: [Text("${localizedText(context).preferredGroups(2)}:"), ...groups()],
    );
  }

  List<Widget> groups() {
    List<GroupFS> groups = (getProvider<LoggedUserProvider>(context, listen: true).groups).where((group) => group.id != null).toList();
    groups.sort((a, b) => a.nameFormatted.compareTo(b.nameFormatted));

    return groups
        .map((group) => FilterChip(
              selected: !getProvider<LoggedUserProvider>(context, listen: true).avoidedGroupsIds.contains(group.id),
              label: Text(group.nameFormatted),
              onSelected: (bool state) {
                // Update in database
                UserRepository().updateGroupPreference(groupId: group.id!, isPreferred: state);

                // Ask in the user if want to change the active thing if the group of the active thing is being avoided or a new group is being added
                if (state == true || LoggedUserProvider.instance.user.activeThingGroup == group.id) {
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
            ))
        .toList();
  }
}
