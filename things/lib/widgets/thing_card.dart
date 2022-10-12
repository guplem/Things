import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:things/models/dependency_fs.dart';
import 'package:things/providers/logged_user_provider.dart';
import 'package:things/models/thing_fs.dart';
import 'package:things/models/user_fs.dart';
import 'package:things/pages/thing_details_page.dart';
import 'package:things/poy/utils/flutter_shortcuts.dart';
import 'package:things/poy/theme/custom_theme.dart';
import 'package:things/poy/extensions/string_extensions.dart';

class ThingCard extends StatelessWidget {
  const ThingCard({required this.thing, Key? key}) : super(key: key);

  final ThingFS thing;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      // https://api.flutter.dev/flutter/material/Card-class.html#:~:text=elevated%2C%20filled%20and%20outlined%20types%2C%20as%20described%20in%3A%20https%3A//m3.material.io/components/cards/overview
      color: Theme.of(context).colorScheme.surfaceVariant,
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.all(CustomTheme.spaceBetweenCards / 2),
      // Because it will have the margin of the next card next to it
      child: StreamBuilder(
          stream: DependencyFS.getStreamOfDependenciesOfThing(thingId: thing.id), // "Weird" stream with 2 integrated streams inside
          builder: (context, AsyncSnapshot<List<QuerySnapshot<DependencyFS>>> snapshot) {
            if (snapshot.hasError) {
              return Text('Something went wrong with dependenciesOfThing stream: ${snapshot.error}');
            }

            if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
              return const Text("Loading dependencies...");
            }

            List<DependencyFS> dependenciesFS = [];
            if (snapshot.connectionState != ConnectionState.done && snapshot.hasData) {
              List<QuerySnapshot<DependencyFS>> querySnapshotData = snapshot.data!.toList();
              if (querySnapshotData[0].docs.isNotEmpty) {
                dependenciesFS.addAll(querySnapshotData[0].docs.map((DocumentSnapshot document) => document.data()! as DependencyFS).toList());
              }
              if (querySnapshotData[1].docs.isNotEmpty) {
                dependenciesFS.addAll(querySnapshotData[1].docs.map((DocumentSnapshot document) => document.data()! as DependencyFS).toList());
              }
            }

            return ListTile(
              horizontalTitleGap: CustomTheme.spaceHorizontal,
              // Space between leading and title/subtitle
              minVerticalPadding: 0,
              // Space between title/subtitle and top/bottom edges
              minLeadingWidth: 0,
              // Minimum size of the leading widget
              contentPadding: CustomTheme.paddingInnerCard,
              //.copyWith(left: 0, right: 0),
              // Padding around the card ListTile
              //isThreeLine: true, // Won't work without "subtitle"
              title: !thing.name.isNullOrEmpty ? Text(thing.name!.capitalizeFirstLetter()! + " (${dependenciesFS.length.toString()})") : null,
              subtitle: !thing.description.isNullOrEmpty ? Text(thing.description!.capitalizeFirstLetter()!) : null,
              onTap: () => FlutterShortcuts.pushPage(context, ThingDetailsPage(thingOriginal: thing, dependenciesBidirectionalOriginal: dependenciesFS)),
              leading: Tooltip(
                message: thing.completionDate == null ? "Mark as completed" : 'Completed on "${thing.completionDate!.toLocal().toString().split(".")[0]}"',
                child: IconButton(
                    padding: EdgeInsets.zero,
                    icon: thing.completionDate == null ? const Icon(Icons.check_box_outline_blank_rounded) : const Icon(Icons.check_box_rounded),
                    onPressed: () {
                      bool isBeingCompleted = thing.completionDate == null;
                      if (isBeingCompleted && Provider.of<LoggedUserProvider>(context, listen: false).user.activeThing == thing.id) {
                        UserFS.saveLoggedUser(Provider.of<LoggedUserProvider>(context, listen: false).user.copyWith(activeThing: null));
                      }
                      ThingFS.save(
                        thing:
                            thing.copyWith(completionDate: isBeingCompleted ? DateTime.now().toUtc() : null), /*groupId: Provider.of<LoggedUserProvider>(context, listen: false).user.selectedGroup!*/
                      );
                    }),
              ),
              trailing: thing.completionDate == null
                  ? IconButton(
                      padding: EdgeInsets.zero,
                      icon: Provider.of<LoggedUserProvider>(context).user.activeThing == thing.id ? const Icon(Icons.pause_rounded) : const Icon(Icons.play_arrow_rounded),
                      onPressed: () => UserFS.trySetRemoveOrSwitchSelectedThingOnLoggedUser(context: context, newThing: thing))
                  : const SizedBox.shrink(),
            );
          }),
    );
  }
}
