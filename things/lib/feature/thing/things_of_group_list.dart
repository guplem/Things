import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "package:things/custom_widgets/library.dart";
import "package:things/feature/dependency/model/dependency_fs.dart";
import "package:things/feature/group/model/group_fs.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/flutter_essentials/widgets/gap.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/feature/thing/thing_preview.dart";
import "package:things/router/app_router.gr.dart";

class ThingsOfGroupLIst extends StatelessWidget {
  final String groupId;
  final GroupFS? group;

  const ThingsOfGroupLIst({Key? key, required this.groupId, this.group}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Set<ThingFS>>(
      stream: ThingFS.thingsInGroupStream(groupId: groupId),
      builder: (BuildContext context, AsyncSnapshot<Set<ThingFS>> thingsSnapshot) {
        if (thingsSnapshot.hasError) {
          return Center(child: Text(localizedText(context).somethingWentWrongWith("things in group stream: ${thingsSnapshot.error}")));
        }

        if (thingsSnapshot.connectionState == ConnectionState.waiting && !thingsSnapshot.hasData) {
          return Center(child: Text(localizedText(context).loading(localizedText(context).thing(2))));
        }

        List<ThingFS> thingsFS = [];
        if (thingsSnapshot.data?.isNotEmpty ?? false) {
          // setState(() {
          thingsFS = thingsSnapshot.data?.toList() ?? [];
          thingsFS.removeWhere((ThingFS thing) => thing.deletionDate != null);
          thingsFS.sort((b, a) => (a.completionDate ?? DateTime.now()).compareTo(b.completionDate ?? DateTime.now()));
          // });
        }

        return Column(
          children: [
            StreamBuilder<GroupFS?>(
                stream: GroupFS.groupStream(groupId: groupId),
                builder: (BuildContext context, AsyncSnapshot<GroupFS?> groupSnapshot) {
                  return Row(
                    children: [
                      TitleSection(groupSnapshot.data?.nameFormatted ?? group?.nameFormatted ?? ""),
                      const Gap.horizontal(),
                      IconButton(
                        tooltip: localizedText(context).edit,
                        icon: const Icon(Icons.edit_rounded),
                        onPressed: () => context.router.push(GroupRoute(groupId: groupId, group: groupSnapshot.data)),
                      ),
                    ],
                  );
                }),

            if (thingsFS.isEmpty) Text(localizedText(context).noSomethingHaveBeenCreated(localizedText(context).thing(2))),

            // Data has been loaded
            StreamBuilder(
                stream: DependencyFS.dependenciesOfGroupStream(groupId: groupId),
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

                  return Column(
                    children: [
                      if (thingsFS.isNotEmpty)
                        ...thingsFS
                            .map((ThingFS thing) => ThingPreview(
                                  thing: thing,
                                  bidirectionalDependencies: groupBidirectionalDependencies.where((element) => element.dependent.thingId == thing.id || element.required.thingId == thing.id).toSet(),
                                ))
                            .toList(),
                    ],
                  );
                }),
          ],
        );
      },
    );
  }
}
