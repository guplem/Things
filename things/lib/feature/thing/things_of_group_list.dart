import "package:auto_route/auto_route.dart";
import "package:cloud_firestore/cloud_firestore.dart";
import "package:flutter/material.dart";
import "package:things/custom_widgets/library.dart";
import "package:things/feature/dependency/model/dependency_fs.dart";
import "package:things/feature/group/model/group_fs.dart";
import "package:things/feature/thing/thing_active_preview.dart";
import "package:things/feature/auth/logged_user_provider.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/flutter_essentials/utils/internet_connectivity_provider.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/router/app_router.gr.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/theme/theme.dart";
import "package:things/feature/group/groups_selected_editor.dart";
import "package:things/feature/thing/thing_preview.dart";

class ThingsOfGroupLIst extends StatelessWidget {
  final String groupId;
  final GroupFS? group;

  const ThingsOfGroupLIst({Key? key, required this.groupId, this.group}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot<ThingFS>>(
      stream: ThingFS.thingsInGroupStream(groupId: groupId),
      builder: (context, thingsSnapshot) {
        if (thingsSnapshot.hasError) {
          return Center(child: Text(localizedText(context).somethingWentWrongWith("things in group stream: ${thingsSnapshot.error}")));
        }

        if (thingsSnapshot.connectionState == ConnectionState.waiting && !thingsSnapshot.hasData) {
          return Center(child: Text(localizedText(context).loading(localizedText(context).thing(2))));
        }

        List<ThingFS> thingsFS = [];
        if (thingsSnapshot.data?.docs.isNotEmpty ?? false) {
          // setState(() {
          thingsFS = thingsSnapshot.data?.docs.map((DocumentSnapshot document) => document.data()! as ThingFS).toList() ?? [];
          thingsFS.removeWhere((ThingFS thing) => thing.deletionDate != null);
          thingsFS.sort((b, a) => (a.completionDate ?? DateTime.now()).compareTo(b.completionDate ?? DateTime.now()));
          // });
        }

        return Column(
          children: [
            if (group != null) TitleSection(group!.name ?? group!.description ?? localizedText(context).withoutName),

            if (thingsFS.isEmpty) Text(localizedText(context).noSomethingHaveBeenCreated(localizedText(context).thing(2))),

            // Data has been loaded
            StreamBuilder(
                stream: DependencyFS.dependenciesOfGroupStream(groupId: groupId),
                builder: (context, AsyncSnapshot<List<QuerySnapshot<DependencyFS>>> snapshotDependencies) {
                  if (snapshotDependencies.hasError) {
                    return Text(localizedText(context).somethingWentWrongWith("dependenciesOfThing stream: ${snapshotDependencies.error}"));
                  }

                  if (snapshotDependencies.connectionState == ConnectionState.waiting && !snapshotDependencies.hasData) {
                    return Text(localizedText(context).loading(localizedText(context).dependency(2)));
                  }

                  Set<DependencyFS> groupBidirectionalDependencies = {};
                  if (snapshotDependencies.connectionState != ConnectionState.done && snapshotDependencies.hasData) {
                    List<QuerySnapshot<DependencyFS>> querySnapshotData = snapshotDependencies.data!.toList();
                    if (querySnapshotData[0].docs.isNotEmpty) {
                      groupBidirectionalDependencies.addAll(querySnapshotData[0].docs.map((DocumentSnapshot document) => document.data()! as DependencyFS).toList());
                    }
                    if (querySnapshotData[1].docs.isNotEmpty) {
                      groupBidirectionalDependencies.addAll(querySnapshotData[1].docs.map((DocumentSnapshot document) => document.data()! as DependencyFS).toList());
                    }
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
