import "package:flutter/foundation.dart";
import "package:flutter/material.dart";
import "package:things/global/widgets/library.dart";
import "package:things/feature/group/data/group_fs.dart";
import "package:things/feature/group/data/group_repository.dart";
import "package:things/feature/thing/data/thing_repository.dart";
import "package:things/feature/thing/data/thing_fs.dart";
import "package:things/feature/user/user_members_editor.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/feature/thing/thing_preview.dart";
import "package:things/router/app_router.dart";
import "package:things/router/app_router.gr.dart";
import "package:things/theme/theme_custom.dart";

/// A scrollable list of Things belonging to a Group with pagination support.
///
/// Optimized for performance with the PerformanceList widget which provides:
/// - Efficient widget caching
/// - Smart pagination
/// - Memory-efficient rendering
/// - Minimal rebuilds
class ThingsOfGroupList extends StatefulWidget {
  /// The unique identifier of the group whose things should be displayed
  final String groupId;

  /// Controller for the scrollable list, used for pagination and position tracking
  final ScrollController scrollController;

  const ThingsOfGroupList({super.key, required this.groupId, required this.scrollController});

  @override
  State<ThingsOfGroupList> createState() => _ThingsOfGroupListState();
}

class _ThingsOfGroupListState extends State<ThingsOfGroupList> with AutomaticKeepAliveClientMixin {
  // Keep this widget alive when it's not visible (for better UX when navigating back)
  @override
  bool get wantKeepAlive => true;

  /// Data source for things belonging to the specified group
  late final ValueListenable<List<ValueNotifier<ThingFS>>> _thingsNotifier;

  /// Data source for the group's information
  late final ValueListenable<GroupFS?> _groupNotifier;

  /// All things available from the data source
  List<ThingFS> _allAvailableThings = [];

  @override
  void initState() {
    super.initState();
    // Initialize data sources
    _thingsNotifier = ThingRepository().getThingsOfGroup(widget.groupId);
    _groupNotifier = GroupRepository().get([widget.groupId]).first;
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required by AutomaticKeepAliveClientMixin

    return ValueListenableBuilder<List<ValueNotifier<ThingFS>>>(
      valueListenable: _thingsNotifier,
      builder: (context, thingsList, _) {
        // Convert list of notifiers to list of ThingFS objects
        _allAvailableThings = thingsList.map((notifier) => notifier.value).toList();
        return PerformanceList<ThingFS>(
          scrollController: widget.scrollController,
          items: _allAvailableThings,
          itemIdExtractor: (thing) => thing.id!,
          prefixWidgets: [_buildGroupHeaderSection(context)],
          emptyWidget: SmartPaddingCenterColumn(
            child: Text(localizedText(context).noSomethingHaveBeenCreated(localizedText(context).thing(2))),
          ),
          loadingWidget: const CircularProgressIndicator(),
          itemBuilder: (context, thing, _) {
            return SmartPaddingCenterColumn(
              child: ThingPreview(
                key: ValueKey(thing.id),
                thingId: thing.id!,
              ),
            );
          },
        );
      },
    );
  }

  /// Builds the group header section with group information and actions
  Widget _buildGroupHeaderSection(BuildContext context) {
    return SmartPaddingCenterColumn(
      child: Padding(
        padding: const EdgeInsets.only(top: ThemeCustom.spaceVertical),
        child: ValueListenableBuilder<GroupFS?>(
          valueListenable: _groupNotifier,
          builder: (context, group, _) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    UserMembersEditor(initialValue: group?.members, showEditButton: false, onUpdate: (_) {}),
                    TitleSection(group?.nameFormatted ?? localizedText(context).thing(2)),
                    const Gap.horizontal(),
                    IconButton(
                      tooltip: localizedText(context).edit,
                      icon: const Icon(Icons.edit_rounded),
                      onPressed: () => AppRouter().navigate(GroupRoute(groupId: widget.groupId)),
                    ),
                  ],
                ),
                const Gap.vertical(),
                Text(
                  " ${_thingsNotifier.value.length} ${localizedText(context).thing(_thingsNotifier.value.length)}",
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const Gap.vertical(),
              ],
            );
          },
        ),
      ),
    );
  }
}
