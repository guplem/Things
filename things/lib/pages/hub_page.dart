import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:things/models/thing_fs.dart';
import 'package:things/poy/center_column_dynamic_padding.dart';
import 'package:things/poy/utils/flutter_shortcuts.dart';
import 'package:things/theme/custom_theme.dart';
import 'package:things/views/things_list.dart';

import 'group_details_page.dart';
import 'thing_details_page.dart';
import 'group_selector_page.dart';
import '../models/user_fs.dart';

class HubPage extends StatelessWidget {
  HubPage({Key? key}) : super(key: key);

  CollectionReference usersCollection = FirebaseFirestore.instance.collection('users').withConverter<UserFS>(
        fromFirestore: (snapshot, _) => UserFS.fromJson(snapshot.data()!),
        toFirestore: (dataObj, _) => dataObj.toJson(),
      );

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot<UserFS>>(
      stream: UserFS.getStreamLoggedUserDocument(),
      builder: (BuildContext context, AsyncSnapshot<DocumentSnapshot<UserFS>> userSnapshot) {
        if (userSnapshot.connectionState == ConnectionState.waiting) {
          return getHubScaffold(context, null, const Text("Loading users..."));
        }

        if (!userSnapshot.hasData || !userSnapshot.data!.exists) {
          print("User did not exist. Creating a new one");

          usersCollection.doc(FirebaseAuth.instance.currentUser!.uid).set(const UserFS(selectedGroup: ""));

          return getHubScaffold(context, null, const Text('User does not exist yet'));
        }

        if (userSnapshot.hasError) {
          print('Something went wrong with user stream: ${userSnapshot.error}');
          return getHubScaffold(context, null, Text('Something went wrong with user stream: ${userSnapshot.error}'));
        }

        UserFS userFS = userSnapshot.data!.data()!;

        return getHubScaffold(
            context,
            userFS.selectedGroup,
            Column(
              mainAxisSize: MainAxisSize.min,
              //crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextButton(
                  child: Text("Selected group id: '${userFS.selectedGroup}'"),
                  onPressed: () => FlutterShortcuts.pushPage(context, GroupSelectorPage()),
                ),
                CenterColumnDynamicPadding(
                  child: ActiveThing(user: userFS),
                ),
                const SizedBox(height: CustomTheme.cardPaddingBetweenCards),
                Expanded(
                  child: CenterColumnDynamicPadding(
                    child: ThingsList(userFS),
                  ),
                ),
              ],
            ));
      },
    );
  }

  getHubScaffold(context, selectedGroup, body) {
    return Scaffold(
      floatingActionButton: selectedGroup == null
          ? const SizedBox.shrink()
          : FloatingActionButton.extended(
              onPressed: () => FlutterShortcuts.pushPage(context, ThingDetailsPage(selectedGroup: selectedGroup, thingOriginal: null)),
              tooltip: "New thing",
              label: const Text("New thing"),
              icon: const Icon(Icons.add),
            ),
      body: body,
    );
  }
}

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
              ? const Center(
                  child: Text("No active thing"),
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
