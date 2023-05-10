import "package:auto_route/auto_route.dart";
import "package:cloud_firestore/cloud_firestore.dart";
import "package:flutter/material.dart";
import "package:things/feature/dependency/model/dependency_fs.dart";
import "package:things/feature/thing/thing_active_preview.dart";
import "package:things/feature/auth/logged_user_provider.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/flutter_essentials/utils/internet_connectivity_provider.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/router/app_router.gr.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/theme/theme.dart";
import "package:things/feature/group/groups_selected_view.dart";
import "package:things/feature/thing/thing_preview.dart";

class ThingsList extends StatelessWidget {
  const ThingsList({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (getProvider<LoggedUserProvider>(context, listen: true).user.selectedGroup.isNullOrEmpty) {
      return Center(
          child: FilledButton(
        onPressed: () => context.router.push(const GroupSelectorRoute()),
        child: Text(localizedText(context).selectA(localizedText(context).group(1))),
      ));
    }

    return StreamBuilder<QuerySnapshot<ThingFS>>(
      stream: ThingFS.thingsInGroupStream(groupId: getProvider<LoggedUserProvider>(context, listen: true).user.selectedGroup!),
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
            if (thingsSnapshot.hasData && thingsSnapshot.connectionState == ConnectionState.waiting) const LoadingSpinnerIndicator(), // Waiting for some data to be loaded
            if (thingsFS.isEmpty) Text(localizedText(context).noSomethingHaveBeenCreated(localizedText(context).thing(2))),

            // Data has been loaded
            StreamBuilder(
                stream: DependencyFS.dependenciesOfGroupStream(groupId: getProvider<LoggedUserProvider>(context, listen: true).user.selectedGroup), // "Weird" stream with 2 integrated streams inside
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
                      if (thingsFS.isNotEmpty) const ThingActivePreview(),
                      Text(getProvider<LoggedUserProvider>(context, listen: true).user.toJson().toString()),
                      const Gap.vertical(),
                      Row(
                        children: [
                          const GroupSelectedView(),
                          const Spacer(),
                          getProvider<InternetConnectivityProvider>(context, listen: true).isConnected ? const Icon(Icons.wifi_rounded) : const Icon(Icons.wifi_off_rounded),
                        ],
                      ),
                      const SizedBox(height: ThemeCustom.spaceVertical / 2),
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
