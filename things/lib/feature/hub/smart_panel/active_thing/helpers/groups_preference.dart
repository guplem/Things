import "package:flutter/material.dart";
import "package:things/feature/auth/logged_user_provider.dart";
import "package:things/feature/group/model/group_fs.dart";
import "package:things/feature/user/model/user_fs.dart";
import "package:things/flutter_essentials/library.dart";

class GroupPreference extends StatefulWidget {
  const GroupPreference({super.key});

  @override
  State<GroupPreference> createState() => _GroupPreferenceState();
}

class _GroupPreferenceState extends State<GroupPreference> {
  @override
  Widget build(BuildContext context) {
    return Wrap(
      children: [const Text("Preferred groups"), ...groups()],
    );
  }

  List<Widget> groups() {
    List<GroupFS> groups = (getProvider<LoggedUserProvider>(context, listen: true).groups).where((group) => group.id != null).toList();
    groups.sort((a, b) => a.nameFormatted.compareTo(b.nameFormatted));

    return groups
        .map((group) => FilterChip(
              selected: getProvider<LoggedUserProvider>(context, listen: true).avoidedGroupsIds.contains(group.id),
              label: Text(group.nameFormatted),
              onSelected: (bool state) => UserFS.setGroupPreference(groupId: group.id!, isPreferred: state),
            ))
        .toList();
  }
}
