import "package:flutter/foundation.dart";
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

class ThingsOfGroupList extends StatefulWidget {
  final String groupId;
  final ScrollController scrollController;

  const ThingsOfGroupList({super.key, required this.groupId, required this.scrollController});

  @override
  State<ThingsOfGroupList> createState() => _ThingsOfGroupListState();
}

class _ThingsOfGroupListState extends State<ThingsOfGroupList> {
  late final ValueListenable<List<ValueNotifier<ThingFS>>> _things;
  late final ValueListenable<GroupFS?> _group;

  @override
  void initState() {
    super.initState();
    _things = ThingRepository().getThingsOfGroup(widget.groupId);
    _group = GroupRepository().dataNotifiersOf([widget.groupId]).first;
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<ValueNotifier<ThingFS>>>(
      valueListenable: _things,
      builder: (context, thingsList, _) {
        return CustomScrollView(
          controller: widget.scrollController,
          slivers: [
            // Group Header
            SliverToBoxAdapter(
              child: SmartPaddingCenterColumn(
                child: Padding(
                  padding: const EdgeInsets.only(top: ThemeCustom.spaceVertical),
                  child: ValueListenableBuilder<GroupFS?>(
                      valueListenable: _group,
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
                              " ${thingsList.length} ${localizedText(context).thing(thingsList.length)}",
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            const Gap.vertical(),
                          ],
                        );
                      }),
                ),
              ),
            ),

            // Empty State or List of Things
            thingsList.isEmpty
                ? SliverToBoxAdapter(
                    child: SmartPaddingCenterColumn(
                      child: Text(localizedText(context).noSomethingHaveBeenCreated(localizedText(context).thing(2))),
                    ),
                  )
                : SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        return SmartPaddingCenterColumn(
                          child: ThingPreview(
                            key: ValueKey(thingsList[index].value.id),
                            thingId: thingsList[index].value.id!,
                          ),
                        );
                      },
                      childCount: thingsList.length,
                    ),
                  ),
          ],
        );
      },
    );
  }
}
