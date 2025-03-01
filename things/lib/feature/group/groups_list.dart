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
      valueListenable: GroupRepository().dataNotifiers,
      builder: (BuildContext context, groups, child) {
        return Column(
          children: [
            const Gap.vertical(),
            ...groups.map((ValueNotifier<GroupFS> notifier) {
              return GroupPreview(groupId: notifier.value.id!);
            }),
            const Gap.vertical(),
            Align(
              child: FilledButton.tonal(
                onPressed: () => GroupCreation.openInDialog(context),
                child: Text(localizedText(context).createNewMasc(localizedText(context).group(1).toLowerCase())),
              ),
            ),
            const Gap.vertical(),
          ].toList(),
        );
      },
    );
  }
}
