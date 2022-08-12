import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:things/poy/utils/flutter_shortcuts.dart';

import 'create_group_page.dart';

class Hub extends StatelessWidget {
  Hub({Key? key}) : super(key: key);

  final Stream<QuerySnapshot> _groupsStream = FirebaseFirestore.instance.collection('groups').where('members', arrayContains: FirebaseAuth.instance.currentUser!.uid).snapshots();
  final Stream<DocumentSnapshot> _userStream = FirebaseFirestore.instance.collection('users').doc("FirebaseAuth.instance.currentUser!.uid").snapshots();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<QuerySnapshot>(
        stream: _groupsStream,
        builder: (BuildContext context, AsyncSnapshot<QuerySnapshot> groupsSnapshot) {
          if (groupsSnapshot.hasError) {
            return Text('Something went wrong with groups stream: ${groupsSnapshot.error}');
          }

          if (groupsSnapshot.connectionState == ConnectionState.waiting) {
            return const Text("Loading groups...");
          }

          if (groupsSnapshot.data!.docs.isNotEmpty) {
            return ListView(
              children: groupsSnapshot.data!.docs.map((DocumentSnapshot document) {
                Map<String, dynamic> data = document.data()! as Map<String, dynamic>;
                return ListTile(
                  title: Text(data['name'] ?? ""),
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
