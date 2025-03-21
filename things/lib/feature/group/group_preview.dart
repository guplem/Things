import "package:flutter/foundation.dart";
import "package:flutter/material.dart";
import "package:things/feature/search/search_screen.dart";
import "package:things/global/widgets/library.dart";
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

class GroupPreview extends StatefulWidget {
  const GroupPreview({required this.groupId, super.key});

  final String groupId;

  @override
  State<GroupPreview> createState() => _GroupPreviewState();
}

class _GroupPreviewState extends State<GroupPreview> {
  late final ValueListenable<GroupFS?> _groupListenable;

  @override
  void initState() {
    super.initState();
    _groupListenable = GroupRepository().get([widget.groupId]).first;
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<GroupFS?>(
      valueListenable: _groupListenable,
      builder: (context, group, _) {
        if (group == null) {
          return kDebugMode ? const Text("TODO: Loading...") : const Center(child: CircularProgressIndicator());
        }

        return Hero(
          tag: "group-${group.id ?? group.creationId}",
          child: FilledCard(
            onTap: () {
              if (group.id != null) AppRouter().navigate(SearchRoute(preselectedFilters: SearchScreen.defaultEnabledFiltersWith([group.id!])));
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(context, group),
                _buildDescription(group),
                const Gap.vertical(),
                _buildFooter(context, group),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, GroupFS group) {
    return Row(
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
    );
  }

  Widget _buildDescription(GroupFS group) {
    if (group.description.isNullOrEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(left: ThemeCustom.spaceHorizontal, right: ThemeCustom.spaceHorizontal * 2),
      child: Text(group.description!.capitalizeFirstLetter()!),
    );
  }

  Widget _buildFooter(BuildContext context, GroupFS group) {
    return SizedBox(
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
    );
  }
}
