import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:things/poy/utils/flutter_shortcuts.dart';

class CreateGroupPage extends StatelessWidget {
  const CreateGroupPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    
    // Create a CollectionReference called groups that references the FireStore collection
    CollectionReference groups = FirebaseFirestore.instance.collection('groups');

    return Scaffold(
      appBar: AppBar(),
      body: ElevatedButton(
        onPressed: () {
          groups
              .add({
                'name': "Test. Group created from app",
                'members': [FirebaseAuth.instance.currentUser!.uid /*, more users.... */]
              })
              .then((value) {
                print("Group Added");
                FlutterShortcuts.pop(context);
              })
              .catchError((error) => print("Failed to add group: $error"));
        },
        child: const Text(
          "Create group",
        ),
      ),
    );
  }
}
