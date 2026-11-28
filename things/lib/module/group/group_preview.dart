import "package:flutter/foundation.dart";
import "package:flutter/material.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/global/widgets/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/module/auth/logged_user_service.dart";
import "package:things/module/group/data/group_fs.dart";
import "package:things/module/group/data/group_repository.dart";
import "package:things/module/group/group_members_feedback.dart";
import "package:things/module/search/search_page.dart";
import "package:things/module/thing/thing_creation.dart";
import "package:things/module/user/user_members_editor.dart";
import "package:things/router/app_router.dart";
import "package:things/router/app_router.gr.dart";
import "package:things/theme/app_icons.dart";
import "package:things/theme/theme_custom.dart";

class GroupPreview extends StatefulWidget {
  const GroupPreview({required this.groupId, super.key});

  final String groupId;

  @override
  State<GroupPreview> createState() => _GroupPreviewState();
}

class _GroupPreviewState extends State<GroupPreview> {
  late final ValueListenable<GroupFS?> _groupListenable;

  // Cached rendering properties to avoid expensive recalculations
  GroupFS? _cachedGroup;
  Widget? _cachedHeader;
  Widget? _cachedDescription;
  Widget? _cachedFooter;

  @override
  void initState() {
    super.initState();
    _groupListenable = GroupRepository().get([widget.groupId]).first;
  }

  @override
  void dispose() {
    // Clear cached widgets to prevent memory leaks
    _cachedHeader = null;
    _cachedDescription = null;
    _cachedFooter = null;
    _cachedGroup = null;
    super.dispose();
  }

  /// Updates all cached values only when the Group data changes, reducing unnecessary recalculations
  void _updateCachedValues(GroupFS newGroup, BuildContext context) {
    // Only recalculate if group changed
    if (_cachedGroup != newGroup) {
      _cachedHeader = _buildHeader(context, newGroup);
      _cachedDescription = _buildDescription(newGroup);
      _cachedFooter = _buildFooter(context, newGroup);

      _cachedGroup = newGroup;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<GroupFS?>(
      valueListenable: _groupListenable,
      builder: (context, group, _) {
        if (group == null) {
          return kDebugMode ? const Text("Loading...") : const Center(child: CircularProgressIndicator());
        }

        _updateCachedValues(group, context);

        return FilledCard(
          onTap: () {
            if (group.id != null) AppRouter().navigate(SearchRoute(preselectedFilters: SearchPage.defaultEnabledFiltersWith([group.id!])));
          },
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [?_cachedHeader, ?_cachedDescription, const Gap.vertical(), ?_cachedFooter],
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
          ),
        ),
        IconButton(
          icon: const Icon(AppIcons.edit),
          onPressed: () => AppRouter().navigate(GroupRoute(groupId: group.id!)),
          tooltip: "${localizedText(context).edit} ${localizedText(context).group(1).toLowerCase()}",
        ),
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
            onUpdate: (newMembers) async {
              final String? tooMany = GroupMembersFeedback.checkBeforeWrite(context, before: group.members, after: newMembers);
              if (tooMany != null) {
                GroupMembersFeedback.show(context, tooMany);
                return;
              }
              try {
                await GroupRepository().changeMembers(groupId: group.id!, before: group.members, after: newMembers);
              } catch (error) {
                if (!context.mounted) return;
                GroupMembersFeedback.show(context, GroupMembersFeedback.messageForError(context, error, before: group.members, after: newMembers));
              }
            },
          ),
          IconButton(
            onPressed: () => ThingCreation.openInDialog(context, groupOfThing: group.id),
            icon: const Icon(AppIcons.addTask),
            tooltip: localizedText(context).createNewFem(localizedText(context).thing(1)),
            color: ThemeCustom.colorScheme(context).primary,
          ),
        ],
      ),
    );
  }
}
