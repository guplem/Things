import "package:flutter/material.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/module/auth/logged_user_service.dart";
import "package:things/module/group/data/group_fs.dart";
import "package:things/module/group/data/group_repository.dart";
import "package:things/module/need/data/need_definition.dart";
import "package:things/module/prioritization_algorithm.dart";
import "package:things/module/thing/data/thing_fs.dart";
import "package:things/module/thing/data/thing_repository.dart";
import "package:things/module/user/data/user_fs.dart";
import "package:things/module/user/data/user_repository.dart";
import "package:things/theme/theme_custom.dart";

/// A widget that displays a list of needs categorized by Group as filter chips,
/// allowing the user to select which needs are currently covered.
///
/// When [onSelectionChanged] is null, the widget updates the database immediately on each chip selection
/// and shows a SnackBar asking if the user wants a new active thing.
///
/// When [onSelectionChanged] is provided, the widget calls this callback with the current selection
/// instead of updating the database, allowing for batched updates.
class NeedsCovered extends StatefulWidget {
  const NeedsCovered({super.key, this.onSelectionChanged, this.showTitle = true, this.filterGroupIds});

  /// Callback triggered when selection changes. If null, updates are persisted immediately.
  /// The map contains GroupId -> Set of covered NeedIds.
  final void Function(Map<String, Set<String>> coveredNeedsByGroup)? onSelectionChanged;

  /// Whether to show the title above the need chips.
  final bool showTitle;

  /// If provided, only show needs from these Groups.
  /// If null, shows needs from all user's Groups.
  final Set<String>? filterGroupIds;

  @override
  State<NeedsCovered> createState() => NeedsCoveredState();
}

class NeedsCoveredState extends State<NeedsCovered> {
  /// Map of GroupId -> Set of covered NeedIds (local state for controlled mode)
  late Map<String, Set<String>> _coveredNeedsByGroup;
  bool _initialized = false;

  /// Returns the current map of covered (met) need IDs by group.
  Map<String, Set<String>> get coveredNeedsByGroup => Map<String, Set<String>>.unmodifiable(
    _coveredNeedsByGroup.map((String key, Set<String> value) => MapEntry<String, Set<String>>(key, Set<String>.unmodifiable(value))),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initializeSelection();
      _initialized = true;
    }
  }

  void _initializeSelection() {
    final UserFS? user = LoggedUserService().userNotifier.value;
    final Map<String, Set<String>> unmetNeeds = user?.unmetNeeds ?? <String, Set<String>>{};
    final Set<GroupFS> groups = _getFilteredGroups();

    // Initialize with all needs that are NOT unmet (i.e., covered needs)
    _coveredNeedsByGroup = <String, Set<String>>{};
    for (final GroupFS group in groups) {
      final Set<String> unmetForGroup = unmetNeeds[group.id] ?? <String>{};
      _coveredNeedsByGroup[group.id!] = group.needIds.where((String needId) => !unmetForGroup.contains(needId)).toSet();
    }
  }

  Set<GroupFS> _getFilteredGroups() {
    final Set<GroupFS> allGroups = GroupRepository().rawData;
    if (widget.filterGroupIds == null) {
      return allGroups;
    }
    return allGroups.where((GroupFS group) => widget.filterGroupIds!.contains(group.id)).toSet();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (widget.showTitle)
          Padding(
            padding: const EdgeInsets.only(bottom: ThemeCustom.spaceVertical),
            child: Text(localizedText(context).metNeeds(2), style: ThemeCustom.textTheme(context).titleLarge),
          ),
        ValueListenableBuilder<Set<ValueNotifier<GroupFS?>>>(
          valueListenable: GroupRepository().getAllLoaded,
          builder: (BuildContext context, Set<ValueNotifier<GroupFS?>> groupNotifiers, Widget? child) {
            if (widget.onSelectionChanged != null) {
              // Controlled mode: use local state for selection
              return _buildGroupsView(groupNotifiers, controlled: true);
            } else {
              // Uncontrolled mode: read selection from user notifier
              return ValueListenableBuilder<UserFS?>(
                valueListenable: LoggedUserService().userNotifier,
                builder: (BuildContext context, UserFS? user, Widget? child) {
                  return _buildGroupsView(groupNotifiers, controlled: false, unmetNeeds: user?.unmetNeeds);
                },
              );
            }
          },
        ),
      ],
    );
  }

  Widget _buildGroupsView(Set<ValueNotifier<GroupFS?>> groupNotifiers, {required bool controlled, Map<String, Set<String>>? unmetNeeds}) {
    // Filter and sort groups
    List<ValueNotifier<GroupFS?>> filteredGroupNotifiers =
        groupNotifiers.where((ValueNotifier<GroupFS?> notifier) {
          if (notifier.value == null) return false;
          if (widget.filterGroupIds != null && !widget.filterGroupIds!.contains(notifier.value!.id)) {
            return false;
          }
          // Only show groups that have needs
          return notifier.value!.needs.isNotEmpty;
        }).toList()..sort((ValueNotifier<GroupFS?> a, ValueNotifier<GroupFS?> b) {
          return (a.value?.name ?? "").toLowerCase().compareTo((b.value?.name ?? "").toLowerCase());
        });

    if (filteredGroupNotifiers.isEmpty) {
      return Text(
        localizedText(context).noNeedsInGroup,
        style: ThemeCustom.textTheme(context).bodyMedium?.copyWith(color: ThemeCustom.colorScheme(context).onSurfaceVariant),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: filteredGroupNotifiers.map((ValueNotifier<GroupFS?> groupNotifier) {
        return ValueListenableBuilder<GroupFS?>(
          valueListenable: groupNotifier,
          builder: (BuildContext context, GroupFS? group, Widget? child) {
            if (group == null || group.needs.isEmpty) return const SizedBox.shrink();

            return Padding(
              padding: const EdgeInsets.only(bottom: ThemeCustom.spaceVertical),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  // Group header
                  Text(group.nameFormatted, style: ThemeCustom.textTheme(context).titleSmall),
                  const SizedBox(height: 4),
                  // Need chips
                  Wrap(
                    spacing: ThemeCustom.spaceHorizontal * 0.5,
                    runSpacing: ThemeCustom.spaceVertical * 0.5,
                    children: controlled ? _buildNeedChipsControlled(group) : _buildNeedChipsUncontrolled(group, unmetNeeds?[group.id] ?? <String>{}),
                  ),
                ],
              ),
            );
          },
        );
      }).toList(),
    );
  }

  /// Builds need chips for controlled mode (batched updates via callback).
  List<Widget> _buildNeedChipsControlled(GroupFS group) {
    final List<NeedDefinition> sortedNeeds = group.needs.toList()
      ..sort((NeedDefinition a, NeedDefinition b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

    return sortedNeeds.map((NeedDefinition need) {
      final bool isSelected = _coveredNeedsByGroup[group.id]?.contains(need.id) ?? false;

      return FilterChip(
        selected: isSelected,
        label: Text(need.nameFormatted),
        onSelected: (bool state) {
          setState(() {
            _coveredNeedsByGroup[group.id!] ??= <String>{};
            if (state) {
              _coveredNeedsByGroup[group.id]!.add(need.id);
            } else {
              _coveredNeedsByGroup[group.id]!.remove(need.id);
            }
          });
          widget.onSelectionChanged?.call(_coveredNeedsByGroup);
        },
      );
    }).toList();
  }

  /// Builds need chips for uncontrolled mode (immediate database updates).
  List<Widget> _buildNeedChipsUncontrolled(GroupFS group, Set<String> unmetNeedIds) {
    final List<NeedDefinition> sortedNeeds = group.needs.toList()
      ..sort((NeedDefinition a, NeedDefinition b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

    return sortedNeeds.map((NeedDefinition need) {
      final bool isSelected = !unmetNeedIds.contains(need.id);

      return FilterChip(
        selected: isSelected,
        label: Text(need.nameFormatted),
        onSelected: (bool state) {
          // Update in database
          UserRepository().updateCoveredNeed(groupId: group.id!, needId: need.id, isCovered: state);

          // Ask the user if they want to change the active thing if the need of the active thing is not covered
          if (!state) {
            final ThingFS? activeThing = ThingRepository().rawData.firstWhereOrNull(
              (ThingFS thing) => thing.id == LoggedUserService().userNotifier.value!.activeThing,
            );
            if (activeThing?.needs.contains(need.id) ?? false) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(localizedText(context).doYouWantToGetANewActiveThing),
                  duration: const Duration(seconds: 5),
                  action: SnackBarAction(
                    label: localizedText(context).yes,
                    onPressed: () {
                      ScaffoldMessenger.of(context).hideCurrentSnackBar();
                      UserRepository().updateActiveThing(newThing: null, removeActiveThingIfEqualsGivenThing: true);
                      PrioritizationAlgorithm.updateActiveThing(context);
                    },
                  ),
                  showCloseIcon: true,
                ),
              );
            }
          }
        },
      );
    }).toList();
  }
}
