import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:things/providers/logged_user_provider.dart';
import 'package:things/models/thing_fs.dart';
import 'package:things/models/user_fs.dart';
import 'package:things/pages/group_selector_page.dart';
import 'package:things/poy/extensions/string_extensions.dart';
import 'package:things/poy/utils/flutter_shortcuts.dart';
import 'package:things/theme/custom_theme.dart';
import 'package:things/widgets/active_thing.dart';
import 'package:things/widgets/selected_group.dart';
import 'package:things/widgets/thing_card.dart';

class ThingsList extends StatelessWidget {
  ThingsList({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (Provider.of<LoggedUserProvider>(context).user.selectedGroup.isNullOrEmpty) {
      return Center(
          child: ElevatedButton(
        onPressed: () => FlutterShortcuts.pushPage(context, GroupSelectorPage()),
        child: const Text("Select a group"),
      ));
    }

    return StreamBuilder<QuerySnapshot<ThingFS>>(
      stream: ThingFS.getStreamThingsInGroup(Provider.of<LoggedUserProvider>(context).user.selectedGroup!),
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
            // Data has been loaded
            Positioned.fill(
              child: ListView(
                children: [
                  if (thingsFS.isNotEmpty) ActiveThing(),
                  const SizedBox(height: CustomTheme.paddingBetweenCards),
                  SelectedGroup(),
                  const SizedBox(height: CustomTheme.paddingBetweenCards / 2),
                  if (thingsFS.isNotEmpty) ...thingsFS.map((ThingFS thing) => ThingCard(thing: thing)).toList(),
                  if (thingsFS.isEmpty) Column(children: const [SizedBox(height: 100), Center(child: Text("No Things have been created yet"))],)
                ],
              ),
            ),

            // Waiting for some data to be loaded
            if (thingsSnapshot.hasData && thingsSnapshot.connectionState == ConnectionState.waiting)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: const [
                    CircularProgressIndicator.adaptive(),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}
