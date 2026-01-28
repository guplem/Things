import "package:flutter/material.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/module/auth/logged_user_service.dart";
import "package:things/module/group/data/group_fs.dart";
import "package:things/module/group/data/group_repository.dart";
import "package:things/module/hub/session/groups_preference.dart";
import "package:things/module/hub/session/needs_covered.dart";
import "package:things/module/importance/importance_helper.dart";
import "package:things/module/need/data/need_fs.dart";
import "package:things/module/need/data/need_repository.dart";
import "package:things/module/user/data/group_avoidance_type.dart";
import "package:things/module/user/data/user_fs.dart";
import "package:things/module/user/data/user_repository.dart";
import "package:things/module/user/session_duration.dart";
import "package:things/theme/theme_custom.dart";

/// Shows the session start flow: groups preference → covered needs → minimum importance → session duration picker.
/// This is used when starting a new session to allow the user to configure session preferences.
void showSessionStartFlow(BuildContext context) {
  showGroupsPreferenceDialog(context).then((bool? confirmed) {
    if (confirmed == true) {
      showNeedsPreferenceDialog(context).then((bool? confirmed) {
        if (confirmed == true) {
          showMinimumImportanceDialog(context).then((bool? confirmed) {
            if (confirmed == true) {
              showSessionDurationPicker(context);
            }
          });
        }
      });
    }
  });
}

/// Shows a dialog for selecting preferred groups for the session.
/// Returns true if the user confirmed the selection, false otherwise.
Future<bool?> showGroupsPreferenceDialog(BuildContext context) {
  return showDialog<bool>(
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
        TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(localizedText(context).cancel)),
        FilledButton(onPressed: _onContinue, child: Text(localizedText(context).continueText)),
      ],
    );
  }

  void _onContinue() {
    final Set<String> selectedGroupIds = _groupsPreferenceKey.currentState?.selectedGroupIds ?? {};
    final GroupAvoidanceType avoidanceType = _groupsPreferenceKey.currentState?.selectedAvoidanceType ?? GroupAvoidanceType.deprioritize;

    // Calculate avoided groups: all groups that are NOT selected
    final Set<ValueNotifier<GroupFS?>> allGroupNotifiers = GroupRepository().getAllLoaded.value;
    final Set<String> allGroupIds = allGroupNotifiers.where((notifier) => notifier.value?.id != null).map((notifier) => notifier.value!.id!).toSet();

    final Set<String> avoidedGroupIds = allGroupIds.difference(selectedGroupIds);

    // Update the user's avoided groups and avoidance type in the database
    UserRepository().updateAvoidedGroups(avoidedGroupsIds: avoidedGroupIds);
    UserRepository().updateGroupAvoidanceType(newAvoidanceType: avoidanceType);

    Navigator.of(context).pop(true);
  }
}

/// Shows a dialog for selecting covered needs for the session.
/// Returns true if the user confirmed the selection, false otherwise.
Future<bool?> showNeedsPreferenceDialog(BuildContext context) {
  return showDialog<bool>(
    context: context,
    builder: (BuildContext dialogContext) {
      return _NeedsPreferenceDialog();
    },
  );
}

class _NeedsPreferenceDialog extends StatefulWidget {
  @override
  State<_NeedsPreferenceDialog> createState() => _NeedsPreferenceDialogState();
}

class _NeedsPreferenceDialogState extends State<_NeedsPreferenceDialog> {
  final GlobalKey<NeedsPreferenceState> _needsPreferenceKey = GlobalKey<NeedsPreferenceState>();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(localizedText(context).whichNeedsAreCovered),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(localizedText(context).selectCoveredNeedsForSession, style: ThemeCustom.textTheme(context).bodyMedium),
            const SizedBox(height: ThemeCustom.spaceVertical),
            NeedsPreference(
              key: _needsPreferenceKey,
              showTitle: false,
              onSelectionChanged: (_) {
                // Selection is tracked internally by the widget
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(localizedText(context).cancel)),
        FilledButton(onPressed: _onContinue, child: Text(localizedText(context).continueText)),
      ],
    );
  }

  void _onContinue() {
    final Set<String> coveredNeedIds = _needsPreferenceKey.currentState?.coveredNeedIds ?? {};

    // Calculate unmet needs: all needs that are NOT covered
    final Set<ValueNotifier<NeedFS?>> allNeedNotifiers = NeedRepository().getAllLoaded.value;
    final Set<String> allNeedIds = allNeedNotifiers.where((notifier) => notifier.value?.id != null).map((notifier) => notifier.value!.id!).toSet();

    final Set<String> unmetNeedIds = allNeedIds.difference(coveredNeedIds);

    // Update the user's unmet needs in the database
    UserRepository().updateUnmetNeeds(newUnmetNeeds: unmetNeedIds);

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
  late double _selectedImportance;

  @override
  void initState() {
    super.initState();
    final UserFS? user = LoggedUserService().userNotifier.value;
    _selectedImportance = user?.minimumImportanceRequired ?? 0.0;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(localizedText(context).selectMinimumImportance),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(localizedText(context).minimumImportanceRequiredDescription, style: ThemeCustom.textTheme(context).bodyMedium),
            const SizedBox(height: ThemeCustom.spaceVertical * 2),
            Slider(
              value: _selectedImportance,
              onChanged: (double value) {
                setState(() {
                  _selectedImportance = value;
                });
              },
              label: _getImportanceLabel(_selectedImportance),
              min: 0.0,
              max: 1.0,
              divisions: 3,
            ),
            const SizedBox(height: ThemeCustom.spaceVertical),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(getImportanceIcon(_selectedImportance)),
                const SizedBox(width: ThemeCustom.spaceHorizontal),
                Flexible(child: Text(_getImportanceExplanation(_selectedImportance))),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(localizedText(context).cancel)),
        FilledButton(onPressed: _onContinue, child: Text(localizedText(context).continueText)),
      ],
    );
  }

  String _getImportanceLabel(double importance) {
    if (importance < 0.01) {
      return localizedText(context).anyImportance;
    }
    return getImportanceLabel(context, importance, feminine: false);
  }

  String _getImportanceExplanation(double importance) {
    if (importance < 0.01) {
      return localizedText(context).minimumImportanceRequiredDescription;
    }
    return getImportanceExplanation(context, importance);
  }

  void _onContinue() {
    // Update the user's minimum importance in the database
    UserRepository().updateMinimumImportanceRequired(newMinimumImportance: _selectedImportance);
    Navigator.of(context).pop(true);
  }
}
