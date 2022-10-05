import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:things/models/user_fs.dart';
import 'package:things/pages/settings_page.dart';
import 'package:things/poy/center_column_dynamic_padding.dart';
import 'package:things/poy/utils/flutter_shortcuts.dart';
import 'package:things/views/things_list.dart';

import 'thing_details_page.dart';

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
            CenterColumnDynamicPadding(
              child: ThingsList(userFS),
            ));
      },
    );
  }

  getHubScaffold(context, selectedGroup, body) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("What is next?"),
        actions: [IconButton(onPressed: () => FlutterShortcuts.pushPage(context, SettingsPage()), icon: const Icon(Icons.settings))],
      ),
      floatingActionButton: (selectedGroup == null || selectedGroup == "")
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
