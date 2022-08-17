import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../pages/create_group_page.dart';
import '../models/group_fs.dart';
import '../poy/utils/flutter_shortcuts.dart';

class GroupView extends StatelessWidget {
  GroupView({Key? key}) : super(key: key);

  final Stream<QuerySnapshot<GroupFS>> _groupsStream = FirebaseFirestore.instance
      .collection('groups')
      .where('members', arrayContains: FirebaseAuth.instance.currentUser!.uid)
      .withConverter<GroupFS>(
        fromFirestore: (snapshot, _) => GroupFS.fromJson(snapshot.data()!),
        toFirestore: (dataObj, _) => dataObj.toJson(),
      )
      .snapshots();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<QuerySnapshot<GroupFS>>(
        stream: _groupsStream,
        builder: (BuildContext context, AsyncSnapshot<QuerySnapshot<GroupFS>> groupsSnapshot) {
          if (groupsSnapshot.hasError) {
            return Text('Something went wrong with groups stream: ${groupsSnapshot.error}');
          }

          if (groupsSnapshot.connectionState == ConnectionState.waiting) {
            return const Text("Loading groups...");
          }

          if (groupsSnapshot.data!.docs.isNotEmpty) {
            List<GroupFS> groupsFS = groupsSnapshot.data!.docs.map((DocumentSnapshot document) => document.data()! as GroupFS).toList();

            return ListView(
              children: groupsFS.map((GroupFS group) {
                return ListTile(
                  title: Text(group.name),
                  subtitle: Text("Members: ${ group.members.join(", ") }"),
                );
              }).toList(),
            );
          } else {
            return ElevatedButton(
              onPressed: () {
                FlutterShortcuts.pushPage(context, CreateGroupPage());
              },
              child: const Text("Create group"),
            );
          }
        },
      ),
    );
  }
}
