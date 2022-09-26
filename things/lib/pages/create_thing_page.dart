import 'package:flutter/material.dart';
import 'package:things/models/thing_fs.dart';
import 'package:things/poy/utils/flutter_shortcuts.dart';

class CreateThingPage extends StatefulWidget {
  const CreateThingPage({required this.selectedGroup, this.thingOriginal, Key? key}) : super(key: key);

  final String selectedGroup;
  final ThingFS? thingOriginal;

  @override
  State<CreateThingPage> createState() => _CreateThingPageState();
}

class _CreateThingPageState extends State<CreateThingPage> {
  late final isTaskCreation;
  late final ThingFS thingEdited;

  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  late double priority;
  late Duration? durationMin, durationMax;


  @override
  void initState() {
    isTaskCreation = widget.thingOriginal == null;
    thingEdited = isTaskCreation ? thingDefaults.getDefaultThing() : widget.thingOriginal!;


    _nameController.text = thingEdited.name ?? "";
    _nameController.addListener(() => setState(() {}));
    _descriptionController.text = thingEdited.description ?? "";
    // priority = thingEdited.priority;
    // durationMin = thingEdited.durationMin;
    // durationMax = thingEdited.durationMax;

    super.initState();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(),
      body: ElevatedButton(
        onPressed: () {
          ThingFS.collectionOf(widget.selectedGroup).add(thingEdited).then((value) {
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
