import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutterfire_ui/auth.dart';
import 'package:things/models/thing_fs.dart';
import 'package:things/models/user_fs.dart';
import 'package:things/pages/thing_details_page.dart';
import 'package:things/poy/utils/flutter_shortcuts.dart';
import 'package:things/theme/custom_theme.dart';

class ThingsList extends StatelessWidget {
  ThingsList(this.user, {Key? key}) : super(key: key);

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

        if (thingsSnapshot.connectionState == ConnectionState.waiting && !thingsSnapshot.hasData) {
          return const Text("Loading things...");
        }

        if (thingsSnapshot.data!.docs.isEmpty) {
          return const Center(child: Text("No things yet"));
        }

        List<ThingFS> thingsFS = [];
        if (thingsSnapshot.data!.docs.isNotEmpty) {
          // setState(() {
          thingsFS = thingsSnapshot.data!.docs.map((DocumentSnapshot document) => document.data()! as ThingFS).toList();
          thingsFS.sort((b, a) => (a.completionDate ?? DateTime.now()).compareTo(b.completionDate ?? DateTime.now()));
          // });
        }

        return Stack(
          children: [
            // Data has been loaded
            if (thingsFS.isNotEmpty)
              Positioned.fill(
                child: ListView(
                  children: thingsFS
                      .map((ThingFS thing) => Card(
                            clipBehavior: Clip.antiAlias,
                            margin: const EdgeInsets.all(CustomTheme.cardPaddingBetweenCards / 2), // Because it will have the margin of the next card next to it
                            child: ListTile(
                              contentPadding: CustomTheme.cardInnerPadding,
                              isThreeLine: true,
                              title: Text(thing.name ?? ""),
                              subtitle: Text(thing.description ?? ""),
                              onTap: () => FlutterShortcuts.pushPage(context, ThingDetailsPage(selectedGroup: user.selectedGroup, thingOriginal: thing)),
                              leading: Tooltip(
                                message: thing.completionDate == null ? "Mark as completed" : 'Completed on "${thing.completionDate!.toLocal().toString().split(".")[0]}"',
                                child: IconButton(
                                    icon: thing.completionDate == null ? const Icon(Icons.check_box_outline_blank) : const Icon(Icons.check_box_outlined),
                                    onPressed: () {
                                      bool isBeingCompleted = thing.completionDate == null;
                                      if (isBeingCompleted && user.activeThing == thing.id) {
                                        UserFS.updateLoggedUser(user.copyWith(activeThing: null));
                                      }
                                      ThingFS.save(thing: thing.copyWith(completionDate: isBeingCompleted ? DateTime.now().toUtc() : null), groupId: user.selectedGroup);
                                    }),
                              ),
                              trailing: thing.completionDate == null
                                  ? IconButton(
                                      icon: user.activeThing == thing.id ? const Icon(Icons.pause) : const Icon(Icons.play_arrow),
                                      onPressed: () => UserFS.trySetOrSwitchSelectedThingOnLoggedUser(originalUser: user, thing: thing))
                                  : const SizedBox.shrink(),
                            ),
                          ))
                      .toList(),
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
