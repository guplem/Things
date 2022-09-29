import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:things/models/thing_fs.dart';
import 'package:things/models/user_fs.dart';
import 'package:things/pages/thing_details_page.dart';
import 'package:things/poy/utils/flutter_shortcuts.dart';

class ThingsList extends StatelessWidget {
  const ThingsList(this.user, {Key? key}) : super(key: key);

  final UserFS user;

  @override
  Widget build(BuildContext context) {
    if (user.selectedGroup.isEmpty) {
      return const Center(child: Text("Select a group first"));
    }

    return StreamBuilder<QuerySnapshot<ThingFS>>(
      stream: ThingFS.getStreamThingsOfGroup(user.selectedGroup),
      builder: (BuildContext context, AsyncSnapshot<QuerySnapshot<ThingFS>> thingsSnapshot) {
        if (thingsSnapshot.hasError) {
          return Center(child: Text('Something went wrong with things stream: ${thingsSnapshot.error}'));
        }

        if (thingsSnapshot.connectionState == ConnectionState.waiting) {
          return const Text("Loading things...");
        }

        if (thingsSnapshot.data!.docs.isEmpty) {
          return const Center(child: Text("No things yet"));
        }

        List<ThingFS> thingsFS = [];
        if (thingsSnapshot.data!.docs.isNotEmpty) {
          thingsFS = thingsSnapshot.data!.docs.map((DocumentSnapshot document) => document.data()! as ThingFS).toList();
        }

        return ListView(
          children: ListTile.divideTiles(
            context: context,
            tiles: thingsFS
                .map((ThingFS thing) => ListTile(
                      title: Text(thing.name ?? ""),
                      subtitle: Text(thing.description ?? ""),
                      onTap: () => FlutterShortcuts.pushPage(context, ThingDetailsPage(selectedGroup: user.selectedGroup, thingOriginal: thing)),
                      leading: Tooltip(
                        message: thing.completionDate == null ? "Mark as completed" : 'Completed on "${thing.completionDate!.toLocal().toString().split(".")[0]}"',
                        child: IconButton(
                            icon: thing.completionDate == null ? Icon(Icons.check_box_outline_blank) : Icon(Icons.check_box_outlined),
                            onPressed: () {
                              bool isBeingCompleted = thing.completionDate == null;
                              if (isBeingCompleted && user.activeThing == thing.id) {
                                UserFS.updateLoggedUser(user.copyWith(activeThing: null));
                              }
                              ThingFS.save(thing: thing.copyWith(completionDate: isBeingCompleted ? DateTime.now().toUtc() : null), groupId: user.selectedGroup);
                            }),
                      ),
                      trailing: IconButton(icon: user.activeThing == thing.id ? Icon(Icons.pause) : Icon(Icons.play_arrow), onPressed: () => UserFS.trySetOrSwitchSelectedThingOnLoggedUser(originalUser: user, thing: thing)),
                    ))
                .toList(),
          ).toList(),
        );
      },
    );
  }
}
