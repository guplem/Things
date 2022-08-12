import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:things/poy/utils/flutter_shortcuts.dart';

import 'create_group_page.dart';
import 'group_tasks.dart';

class Hub extends StatelessWidget {
  Hub({Key? key}) : super(key: key);

  final Stream<DocumentSnapshot> _userStream = FirebaseFirestore.instance.collection('users').doc(FirebaseAuth.instance.currentUser!.uid).snapshots();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<DocumentSnapshot>(
        stream: _userStream,
        builder: (BuildContext context, AsyncSnapshot<DocumentSnapshot> userSnapshot) {
          if (!userSnapshot.hasData || !userSnapshot.data!.exists) {
            print("User did not exist. Creating a new one");

            FirebaseFirestore.instance
                .collection('users')
                .doc(FirebaseAuth.instance.currentUser!.uid)
                .set({'selectedGroup': null })
                .then((value) => print("User '${FirebaseAuth.instance.currentUser!.uid}' created"))
                .catchError((error) => print("Failed to create user: $error"));

            return Text('User does not exist yet');
          }

          if (userSnapshot.connectionState == ConnectionState.waiting) {
            return const Text("Loading users...");
          }

          if (userSnapshot.hasError) {
            print('Something went wrong with user stream: ${userSnapshot.error}');
            return Text('Something went wrong with user stream: ${userSnapshot.error}');
          }

          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text("Selected group by user: '${(userSnapshot.data!['selectedGroup'] ?? "")}'"),
              Expanded(
                child: GroupTasks(),
              ),
            ],
          );
        },
      ),
    );
  }
}
