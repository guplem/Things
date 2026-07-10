import "package:flutter/material.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/module/group/data/group_fs.dart";
import "package:things/module/group/data/group_repository.dart";
import "package:things/module/hub/session/groups_preference.dart";
import "package:things/module/hub/session/minimum_importance_preference.dart";
import "package:things/module/hub/session/needs_covered.dart";
import "package:things/module/user/data/group_avoidance_type.dart";
import "package:things/module/user/data/user_repository.dart";
import "package:things/module/user/session_duration.dart";
import "package:things/theme/theme_custom.dart";

/// Shows the session start flow: groups preference → covered needs → minimum importance → session duration picker.
/// This is used when starting a new session to allow the user to configure session preferences.
void showSessionStartFlow(BuildContext context) {
  showGroupsPreferenceDialog(context).then((Set<String>? selectedGroupIds) {
    if (!context.mounted) return;
    if (selectedGroupIds != null) {
      // Check if selected groups have any needs
      if (_selectedGroupsHaveNeeds(selectedGroupIds)) {
        // Show needs dialog if groups have needs
        showNeedsPreferenceDialog(context, filterGroupIds: selectedGroupIds).then((bool? confirmed) {
          if (!context.mounted) return;
          if (confirmed == true) {
            _continueToMinimumImportance(context);
          }
        });
      } else {
        // Skip needs dialog if no needs, but still clear unmet needs
        UserRepository().updateUnmetNeeds(newUnmetNeeds: <String, Set<String>>{});
        _continueToMinimumImportance(context);
      }
    }
  });
}

/// Checks if any of the selected groups have needs defined.
bool _selectedGroupsHaveNeeds(Set<String> selectedGroupIds) {
  final Set<ValueNotifier<GroupFS?>> allGroupNotifiers = GroupRepository().getAllLoaded.value;

  for (final ValueNotifier<GroupFS?> notifier in allGroupNotifiers) {
    final GroupFS? group = notifier.value;
    if (group?.id != null && selectedGroupIds.contains(group!.id)) {
      if (group.needIds.isNotEmpty) {
        return true;
      }
    }
  }

  return false;
}

/// Continues the session start flow with the minimum importance dialog.
void _continueToMinimumImportance(BuildContext context) {
  showMinimumImportanceDialog(context).then((bool? confirmed) {
    if (!context.mounted) return;
    if (confirmed == true) {
      showSessionDurationPicker(context, isSessionStartFlow: true);
    }
  });
}

/// Shows a dialog for selecting preferred groups for the session.
/// Returns the set of selected group IDs if the user confirmed, null otherwise.
Future<Set<String>?> showGroupsPreferenceDialog(BuildContext context) {
  return showDialog<Set<String>>(
    context: context,
    builder: (BuildContext dialogContext) {
      return _GroupsPreferenceDialog();
    },
  );
}

class _GroupsPreferenceDialog extends StatefulWidget {
  @override
  State<_GroupsPreferenceDialog> createState() => _GroupsPreferenceDialogState();
}

class _GroupsPreferenceDialogState extends State<_GroupsPreferenceDialog> {
  final GlobalKey<GroupsPreferenceState> _groupsPreferenceKey = GlobalKey<GroupsPreferenceState>();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(localizedText(context).whichGroupsToWorkOn),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(localizedText(context).selectGroupsForSession, style: ThemeCustom.textTheme(context).bodyMedium),
            const SizedBox(height: ThemeCustom.spaceVertical),
            GroupsPreference(
              key: _groupsPreferenceKey,
              showTitle: false,
              onSelectionChanged: (_) {
                // Selection is tracked internally by the widget
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(null), child: Text(localizedText(context).cancel)),
        FilledButton(onPressed: _onContinue, child: Text(localizedText(context).continueText)),
      ],
    );
  }

  void _onContinue() {
    final Set<String> selectedGroupIds = _groupsPreferenceKey.currentState?.selectedGroupIds ?? <String>{};
    final GroupAvoidanceType avoidanceType = _groupsPreferenceKey.currentState?.selectedAvoidanceType ?? GroupAvoidanceType.deprioritize;

    // Calculate avoided groups: all groups that are NOT selected
    final Set<ValueNotifier<GroupFS?>> allGroupNotifiers = GroupRepository().getAllLoaded.value;
    final Set<String> allGroupIds = allGroupNotifiers.where((notifier) => notifier.value?.id != null).map((notifier) => notifier.value!.id!).toSet();

    final Set<String> avoidedGroupIds = allGroupIds.difference(selectedGroupIds);

    // Update the user's avoided groups and avoidance type in the database
    UserRepository().updateAvoidedGroups(avoidedGroupsIds: avoidedGroupIds);
    UserRepository().updateGroupAvoidanceType(newAvoidanceType: avoidanceType);

    // Return the selected group IDs for filtering needs in the next dialog
    Navigator.of(context).pop(selectedGroupIds);
  }
}

/// Shows a dialog for selecting covered needs for the session.
/// [filterGroupIds] - If provided, only shows needs from these Groups.
/// Returns true if the user confirmed the selection, false otherwise.
Future<bool?> showNeedsPreferenceDialog(BuildContext context, {Set<String>? filterGroupIds}) {
  return showDialog<bool>(
    context: context,
    builder: (BuildContext dialogContext) {
      return _NeedsPreferenceDialog(filterGroupIds: filterGroupIds);
    },
  );
}

class _NeedsPreferenceDialog extends StatefulWidget {
  const _NeedsPreferenceDialog({this.filterGroupIds});

  /// If provided, only show needs from these Groups.
  final Set<String>? filterGroupIds;

  @override
  State<_NeedsPreferenceDialog> createState() => _NeedsPreferenceDialogState();
}

class _NeedsPreferenceDialogState extends State<_NeedsPreferenceDialog> {
  final GlobalKey<NeedsCoveredState> _needsPreferenceKey = GlobalKey<NeedsCoveredState>();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(localizedText(context).whichNeedsAreCovered),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(localizedText(context).selectCoveredNeedsForSession, style: ThemeCustom.textTheme(context).bodyMedium),
            const SizedBox(height: ThemeCustom.spaceVertical),
            NeedsCovered(
              key: _needsPreferenceKey,
              showTitle: false,
              filterGroupIds: widget.filterGroupIds,
              onSelectionChanged: (_) {
                // Selection is tracked internally by the widget
              },
            ),
          ],
        ),
      ),
      actions: <Widget>[
        TextButton(onPressed: () => Navigator.of(context).pop(null), child: Text(localizedText(context).cancel)),
        FilledButton(onPressed: _onContinue, child: Text(localizedText(context).continueText)),
      ],
    );
  }

  void _onContinue() {
    final Map<String, Set<String>> coveredNeedsByGroup = _needsPreferenceKey.currentState?.coveredNeedsByGroup ?? <String, Set<String>>{};

    // Get all groups (or filtered groups)
    final Set<GroupFS> groups = widget.filterGroupIds != null
        ? GroupRepository().rawData.where((GroupFS g) => widget.filterGroupIds!.contains(g.id)).toSet()
        : GroupRepository().rawData;

    // Calculate unmet needs per group: all needs that are NOT covered
    final Map<String, Set<String>> unmetNeedsByGroup = <String, Set<String>>{};
    for (final GroupFS group in groups) {
      final Set<String> coveredForGroup = coveredNeedsByGroup[group.id] ?? <String>{};
      final Set<String> unmetForGroup = group.needIds.difference(coveredForGroup);
      if (unmetForGroup.isNotEmpty) {
        unmetNeedsByGroup[group.id!] = unmetForGroup;
      }
    }

    // Update the user's unmet needs in the database
    UserRepository().updateUnmetNeeds(newUnmetNeeds: unmetNeedsByGroup);

    Navigator.of(context).pop(true);
  }
}

/// Shows a dialog for selecting minimum importance for the session.
/// Returns true if the user confirmed the selection, false otherwise.
Future<bool?> showMinimumImportanceDialog(BuildContext context) {
  return showDialog<bool>(
    context: context,
    builder: (BuildContext dialogContext) {
      return _MinimumImportanceDialog();
    },
  );
}

class _MinimumImportanceDialog extends StatefulWidget {
  @override
  State<_MinimumImportanceDialog> createState() => _MinimumImportanceDialogState();
}

class _MinimumImportanceDialogState extends State<_MinimumImportanceDialog> {
  final GlobalKey<MinimumImportancePreferenceState> _minimumImportanceKey = GlobalKey<MinimumImportancePreferenceState>();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(localizedText(context).selectMinimumImportance),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            MinimumImportancePreference(
              key: _minimumImportanceKey,
              showTitle: false,
              onSelectionChanged: (_) {
                // Selection is tracked internally by the widget
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(null), child: Text(localizedText(context).cancel)),
        FilledButton(onPressed: _onContinue, child: Text(localizedText(context).continueText)),
      ],
    );
  }

  void _onContinue() {
    final double minimumImportance = _minimumImportanceKey.currentState?.minimumImportance ?? 0.0;

    // Update the user's minimum importance in the database
    UserRepository().updateMinimumImportanceRequired(newMinimumImportance: minimumImportance);

    Navigator.of(context).pop(true);
  }
}
