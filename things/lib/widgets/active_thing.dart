import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:things/models/thing_fs.dart';
import 'package:things/models/user_fs.dart';
import 'package:things/theme/custom_theme.dart';

class ActiveThing extends StatelessWidget {
  UserFS user;

  ActiveThing({
    Key? key,
    required this.user,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      // https://api.flutter.dev/flutter/material/Card-class.html#:~:text=elevated%2C%20filled%20and%20outlined%20types%2C%20as%20described%20in%3A%20https%3A//m3.material.io/components/cards/overview
      color: Theme.of(context).colorScheme.surfaceVariant,
      child: Padding(
          padding: CustomTheme.cardInnerPadding,
          child: user.activeThing == null
              ? Column(
            children: [Text("No active thing"), ElevatedButton(onPressed: () async => UserFS.updateLoggedUser(user.copyWith(activeThing: (await ThingFS.getNewActiveThingProposalForUser(user)).id) ), child: Text("Get a random thing"))],
          )
              : StreamBuilder<DocumentSnapshot<ThingFS>>(
              stream: ThingFS.getStreamActiveThingOfUser(user),
              builder: (BuildContext context, AsyncSnapshot<DocumentSnapshot<ThingFS>> thingSnapshot) {
                if (thingSnapshot.hasError) {
                  return Center(child: Text('Something went wrong with active thing stream: ${thingSnapshot.error}'));
                }

                if (thingSnapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: Text("Loading active thing..."));
                }

                ThingFS? thingsFS = thingSnapshot.data!.data();

                if (thingsFS == null) {
                  return const Center(child: Text("Error with active thing"));
                }

                return Center(
                  child: Text("Active thing: ${thingsFS.name ?? ""}"),
                );
              })),
    );
  }
}