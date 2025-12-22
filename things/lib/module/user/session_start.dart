import "package:flutter/material.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/module/group/data/group_fs.dart";
import "package:things/module/group/data/group_repository.dart";
import "package:things/module/hub/session/groups_preference.dart";
import "package:things/module/user/data/group_avoidance_type.dart";
import "package:things/module/user/data/user_repository.dart";
import "package:things/module/user/session_duration.dart";
import "package:things/theme/theme_custom.dart";

/// Shows the session start flow: first the groups preference dialog, then the session duration picker.
/// This is used when starting a new session to allow the user to select which groups they want to work on.
void showSessionStartFlow(BuildContext context) {
  showGroupsPreferenceDialog(context).then((bool? confirmed) {
    if (confirmed == true) {
      showSessionDurationPicker(context);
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
    final GroupAvoidanceType avoidanceType =
        _groupsPreferenceKey.currentState?.selectedAvoidanceType ?? GroupAvoidanceType.deprioritize;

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
