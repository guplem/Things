import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:things/poy/utils/flutter_shortcuts.dart';

import 'create_group_page.dart';
import '../views/group_view.dart';
import '../models/user_fs.dart';

class HubPage extends StatelessWidget {
  HubPage({Key? key}) : super(key: key);

  final Stream<DocumentSnapshot<UserFS>> _userStream = FirebaseFirestore.instance
      .collection('users')
      .doc(FirebaseAuth.instance.currentUser!.uid)
      .withConverter<UserFS>(
        fromFirestore: (snapshot, _) => UserFS.fromJson(snapshot.data()!),
        toFirestore: (dataObj, _) => dataObj.toJson(),
      )
      .snapshots();

  CollectionReference usersCollection = FirebaseFirestore.instance.collection('users').withConverter<UserFS>(
    fromFirestore: (snapshot, _) => UserFS.fromJson(snapshot.data()!),
    toFirestore: (dataObj, _) => dataObj.toJson(),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<DocumentSnapshot<UserFS>>(
        stream: _userStream,
        builder: (BuildContext context, AsyncSnapshot<DocumentSnapshot<UserFS>> userSnapshot) {
          if (!userSnapshot.hasData || !userSnapshot.data!.exists) {
            print("User did not exist. Creating a new one");

            usersCollection.doc(FirebaseAuth.instance.currentUser!.uid).set(UserFS(selectedGroup: ""));

            return Text('User does not exist yet');
          }

          if (userSnapshot.connectionState == ConnectionState.waiting) {
            return const Text("Loading users...");
          }

          if (userSnapshot.hasError) {
            print('Something went wrong with user stream: ${userSnapshot.error}');
            return Text('Something went wrong with user stream: ${userSnapshot.error}');
          }

          UserFS userFS = userSnapshot.data!.data()!;

          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text("Selected group by user: '${userFS.selectedGroup}'"),
              Expanded(
                child: GroupView(),
              ),
            ],
          );
        },
      ),
    );
  }
}
