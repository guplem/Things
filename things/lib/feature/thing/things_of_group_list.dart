import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "package:things/custom_widgets/library.dart";
import "package:things/feature/dependency/data/dependency_fs.dart";
import "package:things/feature/dependency/data/dependency_repository.dart";
import "package:things/feature/group/data/group_fs.dart";
import "package:things/feature/group/data/group_repository.dart";
import "package:things/feature/thing/data/thing_repository.dart";
import "package:things/feature/thing/data/thing_fs.dart";
import "package:things/feature/user/user_members_editor.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/feature/thing/thing_preview.dart";
import "package:things/router/app_router.gr.dart";
import "package:things/theme/theme_custom.dart";
import "package:uuid/uuid.dart";

class ThingsOfGroupList extends StatelessWidget {
  final String groupId;
  final GroupFS? group;
  final ScrollController scrollController;

  const ThingsOfGroupList({Key? key, required this.groupId, this.group, required this.scrollController}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Set<ThingFS>>(
      stream: ThingRepository().fetchAll(previousDocumentIds: [groupId]).stream(),
      builder: (BuildContext context, AsyncSnapshot<Set<ThingFS>> thingsSnapshot) {
        if (thingsSnapshot.hasError) {
          return Center(child: Text(localizedText(context).somethingWentWrongWith("things in group stream: ${thingsSnapshot.error}")));
        }

        if (thingsSnapshot.connectionState == ConnectionState.waiting && !thingsSnapshot.hasData) {
          return Center(child: Text(localizedText(context).loading(localizedText(context).thing(2))));
        }

        List<ThingFS> thingsFS = [];
        if (thingsSnapshot.data?.isNotEmpty ?? false) {
          thingsFS = thingsSnapshot.data?.toList() ?? [];
          thingsFS.removeWhere((ThingFS thing) => thing.deletionDate != null);
          thingsFS.sort((ThingFS a, ThingFS b) => a.compareForSorting(b));
        }

        return StreamBuilder(
            stream: DependencyRepository().dependenciesOfGroup(groupId: groupId).stream<DependencyFS>(),
            builder: (context, AsyncSnapshot<Set<DependencyFS>> snapshotDependencies) {
              if (snapshotDependencies.hasError) {
                return Text(localizedText(context).somethingWentWrongWith("dependenciesOfThing stream: ${snapshotDependencies.error}"));
              }

              if (snapshotDependencies.connectionState == ConnectionState.waiting && !snapshotDependencies.hasData) {
                return Text(localizedText(context).loading(localizedText(context).dependency(2)));
              }

              Set<DependencyFS> groupBidirectionalDependencies = {};
              if (snapshotDependencies.connectionState != ConnectionState.done && snapshotDependencies.hasData) {
                groupBidirectionalDependencies = snapshotDependencies.data!.toSet();
              }

              return ListView.builder(
                  controller: scrollController,
                  itemCount: thingsFS.isEmpty ? 1 : thingsFS.length,
                  itemBuilder: (context, index) {
                    return SmartPaddingCenterColumn(
                      child: Column(
                        children: [
                          if (index == 0)
                            Padding(
                              padding: const EdgeInsets.only(top: ThemeCustom.spaceVertical),
                              child: StreamBuilder<GroupFS?>(
                                  stream: GroupRepository().fetchSingle([groupId]).stream(),
                                  builder: (BuildContext context, AsyncSnapshot<GroupFS?> groupSnapshot) {
                                    return Row(
                                      children: [
                                        UserMembersEditor(initialValue: groupSnapshot.data?.members ?? group?.members, showEditButton: false, onUpdate: (_) {}),
                                        TitleSection(groupSnapshot.data?.nameFormatted ?? group?.nameFormatted ?? localizedText(context).thing(2)),
                                        const Gap.horizontal(),
                                        IconButton(
                                          tooltip: localizedText(context).edit,
                                          icon: const Icon(Icons.edit_rounded),
                                          onPressed: () => context.router.navigate(GroupRoute(groupId: groupId, group: groupSnapshot.data)),
                                        ),
                                      ],
                                    );
                                  }),
                            ),
                          if (thingsFS.isEmpty) Text(localizedText(context).noSomethingHaveBeenCreated(localizedText(context).thing(2))),
                          if (thingsFS.isNotEmpty) // To avoid creation of preview if there is no things, but still display the title
                            ThingPreview(
                              key: ValueKey(thingsFS[index].id ?? const Uuid().v4()),
                              thing: thingsFS[index],
                              bidirectionalDependencies: groupBidirectionalDependencies
                                  .where((element) => DependencyFS.isThingRequired(element, thingsFS[index].asRef()) || DependencyFS.isThingDependent(element, thingsFS[index].asRef()))
                                  .toSet(),
                            ),
                        ],
                      ),
                    );
                  });
            });
      },
    );
  }
}
