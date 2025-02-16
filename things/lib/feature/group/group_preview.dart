import "package:flutter/material.dart";
import "package:things/custom_widgets/library.dart";
import "package:things/feature/auth/logged_user_service.dart";
import "package:things/feature/group/data/group_repository.dart";
import "package:things/feature/thing/thing_creation.dart";
import "package:things/feature/user/user_members_editor.dart";
import "package:things/feature/group/data/group_fs.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/router/app_router.dart";
import "package:things/theme/theme_custom.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/router/app_router.gr.dart";

class GroupPreview extends StatelessWidget {
  const GroupPreview({required this.group, super.key});

  final GroupFS group;

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: "group-${group.id ?? group.creationId}", // creationId used just to have a unique "hero tag". If no thing.id exists, forget about "hero" animations
      child: FilledCard(
        onTap: () {
          if (group.id != null) AppRouter().navigate(ThingsOfGroupRoute(groupId: group.id!, group: group));
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                    child: Padding(
                  padding: const EdgeInsets.only(left: ThemeCustom.spaceHorizontal * 0.5),
                  child: TitleSection(group.nameFormatted, padded: false),
                )),
                IconButton(
                  icon: const Icon(Icons.edit_rounded),
                  onPressed: () => AppRouter().navigate(GroupRoute(groupId: group.id!)),
                  tooltip: "${localizedText(context).edit} ${localizedText(context).group(1).toLowerCase()}",
                )
              ],
            ),
            if (!group.description.isNullOrEmpty)
              Padding(
                padding: const EdgeInsets.only(left: ThemeCustom.spaceHorizontal, right: ThemeCustom.spaceHorizontal * 2),
                child: Text(group.description!.capitalizeFirstLetter()!),
              ),
            const Gap.vertical(),
            SizedBox(
              width: double.infinity,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  UserMembersEditor(
                      hideUsersInPreview: [LoggedUserService().userNotifier.value!.id ?? "dummyId"],
                      initialValue: group.members,
                      onUpdate: (newMembers) {
                        GroupRepository().updateMembers(groupId: group.id!, newMembers: newMembers);
                      }),
                  IconButton(
                    onPressed: () => ThingCreation.openInDialog(context, groupOfThing: group.id),
                    icon: const Icon(Icons.add_task_rounded),
                    tooltip: localizedText(context).createNewFem(localizedText(context).thing(1)),
                    color: ThemeCustom.colorScheme(context).primary,
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}
