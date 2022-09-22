import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:things/models/thing_fs.dart';
import 'package:things/pages/create_thing_page.dart';
import 'package:things/poy/utils/flutter_shortcuts.dart';

class ThingsList extends StatelessWidget {
  const ThingsList(this.selectedGroup, {Key? key}) : super(key: key);

  final String selectedGroup;

  @override
  Widget build(BuildContext context) {
    if (selectedGroup.isEmpty) {
      return const SizedBox.shrink();
    }

    return StreamBuilder<QuerySnapshot<ThingFS>>(
      stream: ThingFS.getStreamThingsOfGroup(selectedGroup),
      builder: (BuildContext context, AsyncSnapshot<QuerySnapshot<ThingFS>> thingsSnapshot) {
        if (thingsSnapshot.hasError) {
          return Text('Something went wrong with things stream: ${thingsSnapshot.error}');
        }

        if (thingsSnapshot.connectionState == ConnectionState.waiting) {
          return const Text("Loading things...");
        }

        List<ThingFS> thingsFS = [];
        if (thingsSnapshot.data!.docs.isNotEmpty) {
          thingsFS = thingsSnapshot.data!.docs.map((DocumentSnapshot document) => document.data()! as ThingFS).toList();
        }

        return ListView(
          children: [
            ElevatedButton(onPressed: () => FlutterShortcuts.pushPage(context, CreateThingPage(selectedGroup)), child: const Text("Create new thing")),
            ...ListTile.divideTiles(
              context: context,
              tiles: thingsFS.map((ThingFS thing) => ListTile(title: Text(thing.name), subtitle: Text(thing.description))).toList(),
            ).toList(),
          ],
        );
      },
    );
  }
}
