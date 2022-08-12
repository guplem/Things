import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:things/poy/utils/flutter_shortcuts.dart';

import 'create_group_page.dart';

class Hub extends StatelessWidget {
  Hub({Key? key}) : super(key: key);

  final Stream<QuerySnapshot> _groupsStream = FirebaseFirestore.instance.collection('groups').where('members', arrayContains: FirebaseAuth.instance.currentUser!.uid).snapshots();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<QuerySnapshot>(
        stream: _groupsStream,
        builder: (BuildContext context, AsyncSnapshot<QuerySnapshot> snapshot) {
          if (snapshot.hasError) {
            return Text('Something went wrong: ' + snapshot.error.toString());
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return Text("Loading...");
          }

          if (snapshot.data!.docs.isNotEmpty) {
            return ListView(
              children: snapshot.data!.docs.map((DocumentSnapshot document) {
                Map<String, dynamic> data = document.data()! as Map<String, dynamic>;
                return ListTile(
                  title: Text(data['name'] ?? ""),
                  subtitle: Text("Group thing"),
                );
              }).toList(),
            );
          } else {
            return ElevatedButton(
              onPressed: () {
                FlutterShortcuts.pushPage(context, CreateGroupPage());
              },
              child: Text("Create group"),
            );
          }
        },
      ),
    );
  }
}
