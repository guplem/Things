import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:things/models/group_fs.dart';
import 'package:things/models/user_fs.dart';
import 'package:things/poy/utils/flutter_shortcuts.dart';

class GroupDetailsPage extends StatelessWidget {
  const GroupDetailsPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(),
      body: ElevatedButton(
        onPressed: () {
          GroupFS.collection.add(GroupFS(name: "Group created from app", members: [FirebaseAuth.instance.currentUser!.uid /*, more users.... */])).then((value) {
            print("Group Added");
            UserFS.updateLoggedUser(UserFS(selectedGroup: value.id)); // TODO: Change from simply the ID to s "json" with the Id and, at least, the name (basic information)
            FlutterShortcuts.pop(context);
          }).catchError((error) => print("Failed to add group: $error"));
        },
        child: const Text(
          "Add new group",
        ),
      ),
    );
  }
}
