import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:things/models/thing_fs.dart';
import 'package:things/models/user_fs.dart';
import 'package:things/poy/utils/flutter_shortcuts.dart';

class CreateThingPage extends StatelessWidget {
  const CreateThingPage({required this.selectedGroup, this.thingOriginal, Key? key}) : super(key: key);

  final String selectedGroup;
  final ThingFS? thingOriginal;

  @override
  Widget build(BuildContext context) {

    ThingFS thingEdited = thingOriginal ?? ThingFS(name: "", description: "");

    return Scaffold(
      appBar: AppBar(),
      body: ElevatedButton(
        onPressed: () {
          ThingFS.collectionOf(selectedGroup)
              .add(ThingFS(name: "Test with typed", description: "created from app"))
              .then((value) {
            print("thing Added");
            FlutterShortcuts.pop(context);
          }).catchError((error) => print("Failed to add thing: $error"));
        },
        child: const Text(
          "Create thing",
        ),
      ),
    );
  }
}
