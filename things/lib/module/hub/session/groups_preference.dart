import "package:flutter/material.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/module/auth/logged_user_service.dart";
import "package:things/module/group/data/group_fs.dart";
import "package:things/module/group/data/group_repository.dart";
import "package:things/module/prioritization_algorithm.dart";
import "package:things/module/user/data/group_avoidance_type.dart";
import "package:things/module/user/data/user_fs.dart";
import "package:things/module/user/data/user_repository.dart";
import "package:things/theme/theme_custom.dart";

/// A widget that displays a list of groups as filter chips, allowing the user to select which groups they want to work on.
///
/// When [onSelectionChanged] is null, the widget updates the database immediately on each chip selection
/// and shows a SnackBar asking if the user wants a new active thing.
///
/// When [onSelectionChanged] is provided, the widget calls this callback with the current selection
/// instead of updating the database, allowing for batched updates.
class GroupsPreference extends StatefulWidget {
  const GroupsPreference({super.key, this.onSelectionChanged, this.showTitle = true});

  /// Callback triggered when selection changes. If null, updates are persisted immediately.
  /// The set contains the IDs of groups that are selected (preferred).
  final void Function(Set<String> selectedGroupIds)? onSelectionChanged;

  /// Whether to show the title above the group chips.
  final bool showTitle;

  @override
  State<GroupsPreference> createState() => GroupsPreferenceState();
}

class GroupsPreferenceState extends State<GroupsPreference> {
  late Set<String> _selectedGroupIds;
  late GroupAvoidanceType _selectedAvoidanceType;
  bool _initialized = false;

  /// Returns the current set of selected (preferred) group IDs.
  Set<String> get selectedGroupIds => Set.unmodifiable(_selectedGroupIds);

  /// Returns the current avoidance type selection.
  GroupAvoidanceType get selectedAvoidanceType => _selectedAvoidanceType;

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
    final Set<ValueNotifier<GroupFS?>> groupNotifiers = GroupRepository().getAllLoaded.value;
    final Set<String> avoidedGroups = user?.avoidedGroups ?? {};

    // Initialize with all groups that are NOT avoided (i.e., preferred groups)
    _selectedGroupIds = groupNotifiers
        .where((notifier) => notifier.value?.id != null && !avoidedGroups.contains(notifier.value!.id))
        .map((notifier) => notifier.value!.id!)
        .toSet();

    _selectedAvoidanceType = user?.groupAvoidanceType ?? GroupAvoidanceType.deprioritize;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.showTitle)
          Padding(
            padding: const EdgeInsets.only(bottom: ThemeCustom.spaceVertical),
            child: Text(localizedText(context).preferredGroups(2), style: ThemeCustom.textTheme(context).titleLarge),
          ),
        ValueListenableBuilder<Set<ValueNotifier<GroupFS?>>>(
          valueListenable: GroupRepository().getAllLoaded,
          builder: (BuildContext context, Set<ValueNotifier<GroupFS?>> groups, Widget? child) {
            if (widget.onSelectionChanged != null) {
              // Controlled mode: use local state for selection
              return Wrap(
                spacing: ThemeCustom.spaceHorizontal * 0.5,
                runSpacing: ThemeCustom.spaceVertical * 0.5,
                children: _groupsWidgetsControlled(groups),
              );
            } else {
              // Uncontrolled mode: read selection from user notifier
              return ValueListenableBuilder<UserFS?>(
                valueListenable: LoggedUserService().userNotifier,
                builder: (BuildContext context, UserFS? user, Widget? child) {
                  return Wrap(
                    spacing: ThemeCustom.spaceHorizontal * 0.5,
                    runSpacing: ThemeCustom.spaceVertical * 0.5,
                    children: _groupsWidgetsUncontrolled(groups, user!.avoidedGroups),
                  );
                },
              );
            }
          },
        ),
        const SizedBox(height: ThemeCustom.spaceVertical),
        _buildAvoidanceTypeSelector(),
      ],
    );
  }

  Widget _buildAvoidanceTypeSelector() {
    if (widget.onSelectionChanged != null) {
      // Controlled mode: use local state
      return _AvoidanceTypeSelector(
        selectedType: _selectedAvoidanceType,
        onChanged: (GroupAvoidanceType type) {
          setState(() {
            _selectedAvoidanceType = type;
          });
          widget.onSelectionChanged?.call(_selectedGroupIds);
        },
      );
    } else {
      // Uncontrolled mode: read from user notifier and update immediately
      return ValueListenableBuilder<UserFS?>(
        valueListenable: LoggedUserService().userNotifier,
        builder: (BuildContext context, UserFS? user, Widget? child) {
          return _AvoidanceTypeSelector(
            selectedType: user?.groupAvoidanceType ?? GroupAvoidanceType.deprioritize,
            onChanged: (GroupAvoidanceType type) {
              final GroupAvoidanceType previousType = user?.groupAvoidanceType ?? GroupAvoidanceType.deprioritize;
              final String? activeThingGroup = user?.activeThingGroup;
              final Set<String> avoidedGroups = user?.avoidedGroups ?? {};

              // Update the avoidance type in the database
              UserRepository().updateGroupAvoidanceType(newAvoidanceType: type);

              // Show snackbar when switching to a more restrictive mode and the active Thing is in an avoided group
              final bool switchingToMoreRestrictive =
                  (previousType == GroupAvoidanceType.deprioritize &&
                      (type == GroupAvoidanceType.avoid || type == GroupAvoidanceType.completelyAvoid)) ||
                  (previousType == GroupAvoidanceType.avoid && type == GroupAvoidanceType.completelyAvoid);
              if (switchingToMoreRestrictive && activeThingGroup != null && avoidedGroups.contains(activeThingGroup)) {
                _showUpdateActiveThingSnackBar();
              }
            },
          );
        },
      );
    }
  }

  /// Shows a snackbar asking the user if they want to get a new active thing to replace the current one.
  void _showUpdateActiveThingSnackBar() {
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

  /// Builds group chips for controlled mode (batched updates via callback).
  List<Widget> _groupsWidgetsControlled(Set<ValueNotifier<GroupFS?>> groupNotifiers) {
    return _buildGroupChips(
      groupNotifiers,
      isSelected: (group) => _selectedGroupIds.contains(group.id),
      onSelected: (group, state) {
        setState(() {
          if (state) {
            _selectedGroupIds.add(group.id!);
          } else {
            _selectedGroupIds.remove(group.id!);
          }
        });
        widget.onSelectionChanged?.call(_selectedGroupIds);
      },
    );
  }

  /// Builds group chips for uncontrolled mode (immediate database updates).
  List<Widget> _groupsWidgetsUncontrolled(Set<ValueNotifier<GroupFS?>> groupNotifiers, Set<String> avoidedGroupsIds) {
    return _buildGroupChips(
      groupNotifiers,
      isSelected: (group) => !avoidedGroupsIds.contains(group.id),
      onSelected: (group, state) {
        // Update in database
        UserRepository().updateGroupPreference(groupId: group.id!, isPreferred: state);

        // Ask in the user if want to change the active thing if the group of the active thing is being avoided or a new group is being added
        if (state == true || LoggedUserService().userNotifier.value!.activeThingGroup == group.id) {
          _showUpdateActiveThingSnackBar();
        }
      },
    );
  }

  /// Builds a list of FilterChip widgets for the given group notifiers.
  /// The [isSelected] function determines if a group should be shown as selected.
  /// The [onSelected] callback is called when a chip is tapped.
  List<Widget> _buildGroupChips(
    Set<ValueNotifier<GroupFS?>> groupNotifiers, {
    required bool Function(GroupFS group) isSelected,
    required void Function(GroupFS group, bool state) onSelected,
  }) {
    List<ValueNotifier<GroupFS?>> groupNotifiersSorted = groupNotifiers.toList()
      ..sort((a, b) => a.value?.nameFormatted.compareTo(b.value?.nameFormatted ?? "") ?? 0);

    return groupNotifiersSorted.map((groupNotifier) {
      return ValueListenableBuilder<GroupFS?>(
        valueListenable: groupNotifier,
        builder: (context, group, child) {
          if (group?.id == null) return const SizedBox.shrink();
          return FilterChip(selected: isSelected(group!), label: Text(group.nameFormatted), onSelected: (bool state) => onSelected(group, state));
        },
      );
    }).toList();
  }
}

/// A widget that allows selecting between different group avoidance types.
class _AvoidanceTypeSelector extends StatelessWidget {
  const _AvoidanceTypeSelector({required this.selectedType, required this.onChanged});

  final GroupAvoidanceType selectedType;
  final void Function(GroupAvoidanceType) onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: ThemeCustom.spaceVertical * 0.5),
          child: Text(localizedText(context).groupsAvoidanceType, style: ThemeCustom.textTheme(context).titleSmall),
        ),
        SegmentedButton<GroupAvoidanceType>(
          segments: [
            ButtonSegment<GroupAvoidanceType>(
              value: GroupAvoidanceType.deprioritize,
              label: Text(localizedText(context).deprioritize),
              tooltip: localizedText(context).deprioritizeGroupsTooltip,
            ),
            ButtonSegment<GroupAvoidanceType>(
              value: GroupAvoidanceType.avoid,
              label: Text(localizedText(context).highlyAvoid),
              tooltip: localizedText(context).highlyAvoidGroupsTooltip,
            ),
            ButtonSegment<GroupAvoidanceType>(
              value: GroupAvoidanceType.completelyAvoid,
              label: Text(localizedText(context).completelyAvoid),
              tooltip: localizedText(context).completelyAvoidGroupsTooltip,
            ),
          ],
          selected: {selectedType},
          onSelectionChanged: (Set<GroupAvoidanceType> selection) {
            if (selection.isNotEmpty) {
              onChanged(selection.first);
            }
          },
        ),
      ],
    );
  }
}
