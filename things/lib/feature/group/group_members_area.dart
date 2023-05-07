import "package:flutter/material.dart";
import "package:things/custom_widgets/library.dart";
import "package:things/feature/group/model/group_fs.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/feature/group/group_members_view.dart";

class GroupMembersArea extends StatelessWidget {
  const GroupMembersArea({required this.originalGroup, required this.onMembersUpdated, Key? key}) : super(key: key);

  final void Function(Set<String> finalSelectedUsers) onMembersUpdated;
  final GroupFS originalGroup;

  @override
  Widget build(BuildContext context) {
    return AreaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TitleOfCard(title: localizedText(context).member(2)),
          GroupMembersView(group: originalGroup, onUpdateUsers: (val) => onMembersUpdated(val)),
        ],
      ),
    );
  }
}
