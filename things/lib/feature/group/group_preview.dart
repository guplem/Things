import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "package:things/custom_widgets/library.dart";
import "package:things/feature/thing/thing_creation.dart";
import "package:things/feature/user/user_members_editor.dart";
import "package:things/feature/group/model/group_fs.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/theme/theme_custom.dart";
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
        onTap: () {
          if (group.id != null) context.router.navigate(ThingsOfGroupRoute(groupId: group.id!, group: group));
        },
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
          title: SizedBox(
            width: double.infinity,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: TitleSection(group.nameFormatted, padded: false)),
                IconButton(
                  icon: const Icon(Icons.edit_rounded),
                  onPressed: () => context.router.navigate(GroupRoute(groupId: group.id!, group: group)),
                  tooltip: "${localizedText(context).edit} ${localizedText(context).group(1).toLowerCase()}",
                )
              ],
            ),
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Gap.vertical(),
              if (!group.description.isNullOrEmpty) Text(group.description!.capitalizeFirstLetter()!),
              const Gap.vertical(),
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.end,
                  children: [
                    UserMembersEditor(
                        initialValue: group.members,
                        onUpdate: (newMembers) {
                          GroupFS.updateMembers(groupId: group.id!, newMembers: newMembers);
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
      ),
    );
  }
}
