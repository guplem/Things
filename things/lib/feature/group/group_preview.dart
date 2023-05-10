import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "package:things/feature/user/user_members_editor.dart";
import "package:things/feature/group/model/group_fs.dart";
import "package:things/feature/auth/logged_user_provider.dart";
import "package:things/feature/user/model/user_fs.dart";
import "package:things/theme/theme.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/router/app_router.gr.dart";

class GroupPreview extends StatelessWidget {
  const GroupPreview({required this.group, Key? key}) : super(key: key);

  final GroupFS group;

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: "group-${group.id ?? group.creationId}", // creationId used just to have a unique "hero tag". If no thing.id exists, forget about "hero" animations
      child: FilledCard(
        onTap: () => context.router.push(GroupRoute(groupId: group.id!, group: group)),
        child: ListTile(
          mouseCursor: SystemMouseCursors.click,
          horizontalTitleGap: ThemeCustom.spaceHorizontal,
          // Space between leading and title/subtitle
          minVerticalPadding: 0,
          // Space between title/subtitle and top/bottom edges
          minLeadingWidth: 0,
          // Minimum size of the leading widget
          contentPadding: ThemeCustom.paddingInnerCard,
          // Padding around the card ListTile
          title: group.name != null ? Text(group.name!.capitalizeFirstLetter()!) : null,
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!group.description.isNullOrEmpty) Text(group.description!.capitalizeFirstLetter()!),
              const SizedBox(height: 12),
              UserMembersEditor(
                  initialValue: group.members,
                  onUpdate: (newMembers) {
                    GroupFS.updateMembers(groupId: group.id!, newMembers: newMembers);
                  })
            ],
          ),
          leading: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Radio<String>(
                value: group.id!,
                groupValue: getProvider<LoggedUserProvider>(context, listen: true).user.selectedGroup,
                onChanged: (String? value) {
                  UserFS.updateSelectedGroup(newSelectedGroupId: group.id!);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
