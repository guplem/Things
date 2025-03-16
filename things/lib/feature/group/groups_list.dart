import "package:flutter/material.dart";
import "package:things/feature/group/data/group_repository.dart";
import "package:things/feature/group/group_creation.dart";
import "package:things/feature/group/group_preview.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/feature/group/data/group_fs.dart";

class GroupsList extends StatelessWidget {
  const GroupsList({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Set<ValueNotifier<GroupFS>>>(
      valueListenable: GroupRepository().getAllLoaded,
      builder: (BuildContext context, groups, child) {
        // Extract groups from notifiers for use with PerformanceList
        final List<GroupFS> groupsList = groups.map((notifier) => notifier.value).toList();

        return PerformanceList<GroupFS>(
          items: groupsList,
          shrinkWrap: true, // Enable shrink wrap for nested scrolling
          physics: const NeverScrollableScrollPhysics(), // Disable scrolling in nested context
          itemIdExtractor: (group) => group.id!,
          emptyWidget: Center(
            child: Text(localizedText(context).noSomethingHaveBeenCreated(localizedText(context).group(2))),
          ),
          prefixWidgets: [const Gap.vertical()],
          bottomPadding: 100, // Space for button and padding
          itemBuilder: (context, group, _) {
            return GroupPreview(groupId: group.id!);
          },
          loadingMoreWidget: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16.0),
            child: FilledButton.tonal(
              onPressed: () => GroupCreation.openInDialog(context),
              child: Text(localizedText(context).createNewMasc(localizedText(context).group(1).toLowerCase())),
            ),
          ),
        );
      },
    );
  }
}
