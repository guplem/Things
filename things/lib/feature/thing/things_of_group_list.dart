import "package:flutter/material.dart";
import "package:things/custom_widgets/library.dart";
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

class ThingsOfGroupList extends StatelessWidget {
  final String groupId;
  final ScrollController scrollController;

  const ThingsOfGroupList({super.key, required this.groupId, required this.scrollController});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Set<ValueNotifier<ThingFS>>>(
      valueListenable: ThingRepository().dataNotifiers,
      builder: (BuildContext context, Set<ValueNotifier<ThingFS>> things, Widget? child) {
        List<ValueNotifier<ThingFS>> thingsList = [];
        if (things.isNotEmpty) {
          thingsList = things.toList();
          thingsList.removeWhere((ValueNotifier<ThingFS> thing) => thing.value.groupId != groupId);
          thingsList.removeWhere((ValueNotifier<ThingFS> thing) => thing.value.deletionDate != null);
          thingsList.sort((ValueNotifier<ThingFS> a, ValueNotifier<ThingFS> b) => a.value.compareForSorting(b.value));
        }

        return ListView.builder(
            controller: scrollController,
            itemCount: thingsList.isEmpty ? 1 : thingsList.length,
            itemBuilder: (context, index) {
              return SmartPaddingCenterColumn(
                child: Column(
                  children: [
                    if (index == 0)
                      Padding(
                        padding: const EdgeInsets.only(top: ThemeCustom.spaceVertical),
                        child: ValueListenableBuilder<GroupFS?>(
                            valueListenable: GroupRepository().dataNotifiersOf([groupId]).first,
                            builder: (BuildContext context, GroupFS? group, Widget? child) {
                              return Row(
                                children: [
                                  UserMembersEditor(initialValue: group?.members, showEditButton: false, onUpdate: (_) {}),
                                  TitleSection(group?.nameFormatted ?? localizedText(context).thing(2)),
                                  const Gap.horizontal(),
                                  IconButton(
                                    tooltip: localizedText(context).edit,
                                    icon: const Icon(Icons.edit_rounded),
                                    onPressed: () => AppRouter().navigate(GroupRoute(groupId: groupId)),
                                  ),
                                ],
                              );
                            }),
                      ),
                    if (thingsList.isEmpty) Text(localizedText(context).noSomethingHaveBeenCreated(localizedText(context).thing(2))),
                    if (thingsList.isNotEmpty && thingsList[index].value.id != null) // To avoid creation of preview if there is no things, but still display the title
                      ThingPreview(
                        key: ValueKey(thingsList[index].value.id),
                        thingId: thingsList[index].value.id!,
                      ),
                  ],
                ),
              );
            });
      },
    );
  }
}
