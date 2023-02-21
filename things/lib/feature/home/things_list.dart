import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:things/feature/dependency/model/dependency_fs.dart';
import 'package:things/feature/user/logged_user_provider.dart';
import 'package:things/feature/thing/model/thing_fs.dart';
import 'package:things/feature/group/group_selector_page.dart';
import 'package:things/utils/extensions/string.dart';
import 'package:things/utils/flutter_shortcuts.dart';
import 'package:things/theme/custom_theme.dart';
import 'package:things/feature/home/active_thing.dart';
import 'package:things/feature/group/selected_group.dart';
import 'package:things/feature/thing/thing_card.dart';
import 'package:things/widgets/gap.dart';

class ThingsList extends StatelessWidget {
  const ThingsList({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (Provider.of<LoggedUserProvider>(context).user.selectedGroup.isNullOrEmpty) {
      return Center(
          child: ElevatedButton(
        onPressed: () => FlutterShortcuts.pushPage(context, const GroupSelectorPage()),
        child: const Text("Select a group"),
      ));
    }

    return StreamBuilder<QuerySnapshot<ThingFS>>(
      stream: ThingFS.thingsInGroupStream(groupId: Provider.of<LoggedUserProvider>(context).user.selectedGroup!),
      builder: (context, thingsSnapshot) {
        if (thingsSnapshot.hasError) {
          return Center(child: Text('Something went wrong with things stream: ${thingsSnapshot.error}'));
        }

        if (thingsSnapshot.connectionState == ConnectionState.waiting && !thingsSnapshot.hasData) {
          return const Center(child: Text("Loading things..."));
        }

        List<ThingFS> thingsFS = [];
        if (thingsSnapshot.data?.docs.isNotEmpty ?? false) {
          // setState(() {
          thingsFS = thingsSnapshot.data?.docs.map((DocumentSnapshot document) => document.data()! as ThingFS).toList() ?? [];
          thingsFS.sort((b, a) => (a.completionDate ?? DateTime.now()).compareTo(b.completionDate ?? DateTime.now()));
          // });
        }

        return Stack(
          children: [
            Positioned.fill(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (thingsSnapshot.hasData && thingsSnapshot.connectionState == ConnectionState.waiting) const CircularProgressIndicator.adaptive(), // Waiting for some data to be loaded
                  if (thingsFS.isEmpty) const Text("No Things have been created yet"),
                ],
              ),
            ),

            // Data has been loaded
            StreamBuilder(
                stream: DependencyFS.dependenciesOfGroupStream(groupId: Provider.of<LoggedUserProvider>(context).user.selectedGroup), // "Weird" stream with 2 integrated streams inside
                builder: (context, AsyncSnapshot<List<QuerySnapshot<DependencyFS>>> snapshot) {
                  if (snapshot.hasError) {
                    return Text('Something went wrong with dependenciesOfThing stream: ${snapshot.error}');
                  }

                  if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
                    return const Text("Loading dependencies...");
                  }

                  Set<DependencyFS> groupBidirectionalDependencies = {};
                  if (snapshot.connectionState != ConnectionState.done && snapshot.hasData) {
                    List<QuerySnapshot<DependencyFS>> querySnapshotData = snapshot.data!.toList();
                    if (querySnapshotData[0].docs.isNotEmpty) {
                      groupBidirectionalDependencies.addAll(querySnapshotData[0].docs.map((DocumentSnapshot document) => document.data()! as DependencyFS).toList());
                    }
                    if (querySnapshotData[1].docs.isNotEmpty) {
                      groupBidirectionalDependencies.addAll(querySnapshotData[1].docs.map((DocumentSnapshot document) => document.data()! as DependencyFS).toList());
                    }
                  }

                  return Positioned.fill(
                    child: ListView(
                      children: [
                        if (thingsFS.isNotEmpty) const ActiveThing(),
                        const Gap.vertical(),
                        const SelectedGroup(),
                        const SizedBox(height: CustomTheme.spaceVertical / 2),
                        if (thingsFS.isNotEmpty)
                          ...thingsFS
                              .map((ThingFS thing) => ThingCard(
                                    thing: thing,
                                    bidirectionalDependencies: groupBidirectionalDependencies.where((element) => element.dependentId == thing.id || element.requiredId == thing.id).toSet(),
                                  ))
                              .toList(),
                      ],
                    ),
                  );
                }),
          ],
        );
      },
    );
  }
}
