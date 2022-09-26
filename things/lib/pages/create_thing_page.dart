import 'package:flutter/material.dart';
import 'package:things/models/thing_fs.dart';
import 'package:things/poy/center_column_dynamic_padding.dart';
import 'package:things/poy/utils/flutter_shortcuts.dart';
import 'package:things/theme/custom_theme.dart';
import 'package:things/widgets/TextFormFieldCustom.dart';

class CreateThingPage extends StatefulWidget {
  const CreateThingPage({required this.selectedGroup, this.thingOriginal, Key? key}) : super(key: key);

  final String selectedGroup;
  final ThingFS? thingOriginal;

  @override
  State<CreateThingPage> createState() => _CreateThingPageState();
}

class _CreateThingPageState extends State<CreateThingPage> {
  late final isTaskCreation;
  late final ThingFS originalThing;

  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  late double priority;
  late Duration durationMin, durationMax;

  @override
  void initState() {
    isTaskCreation = widget.thingOriginal == null;
    originalThing = isTaskCreation ? thingDefaults.getDefaultThing() : widget.thingOriginal!;
    _nameController.addListener(() => setState(() {})); // Para que el botón de guardar se actualice con cualquier actualización del controlador
    _nameController.text = thingDefaults.getNameOrDefault(originalThing);
    _descriptionController.text = thingDefaults.getDescriptionOrDefault(originalThing);
    _descriptionController.addListener(() => setState(() {})); // Para que el botón de guardar se actualice con cualquier actualización del controlador
    priority = thingDefaults.getPriorityOrDefault(originalThing);
    durationMin = thingDefaults.getDurationMinOrDefault(originalThing);
    durationMax = thingDefaults.getDurationMaxOrDefault(originalThing);

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text((!isTaskCreation) ? "Thing Details" : "Create a new Thing"),
      ),
      floatingActionButton: Visibility(
        visible: _nameController.text.isNotEmpty || _descriptionController.text.isNotEmpty,
        child: FloatingActionButton.extended(
          onPressed: () => _saveTask(),
          tooltip: 'Save the task',
          label: Row(
            children: const [Icon(Icons.save), Text('  Save ')], // Spaces for proper positioning of icon-text inside the button
          ),
        ),
      ),
      body: CenterColumnDynamicPadding(
        child: ListView(
          children: [
            const SizedBox(height: CustomTheme.cardPaddingBetweenCards * 2),
            // Padding(
            //   padding: CustomTheme.standardHorizontalPadding,
            //   child: BigTitle(widget.task?.name ?? "Create a new task"),
            // ),
            TextFormFieldCustom(controller: _nameController, label: 'Name'),
             const SizedBox(height: CustomTheme.cardPaddingBetweenCards),
            TextFormFieldCustom(controller: _descriptionController, label: 'Description'),
            // const SizedBox(height: CustomTheme.standardSeparation / 2),
            // TaskPriorityConfiguration(initialValue: priority, onUpdate: (newValue) => setState(() => priority = newValue)),
            // const SizedBox(height: CustomTheme.standardSeparation / 2),
            // TaskDurationConfiguration(
            //     initialValueMin: durationMin,
            //     initialValueMax: durationMax,
            //     onSave: (min, max) => setState(() {
            //       durationMin = min;
            //       durationMax = max;
            //       print("Setting state of page details with $min and $max");
            //     })),
            // const SizedBox(height: CustomTheme.standardSeparation / 2),
            // TaskParticipantsConfiguration(
            //     taskParticipants: widget.participants, // participations.map((e) => e.userData).toSet(),
            //     onSave: (newParticipants) => setState(() {
            //       widget.participants = newParticipants
            //           .map((e) => TaskParticipation(accepted: false, task: widget.task.id, user: e.user))
            //           .toSet(); //newParticipants.map((e) => TaskUserData(userData: e, task: widget.task!)).toSet();
            //     })),
            // const SizedBox(height: CustomTheme.standardSeparation * 5), // Space underneath
          ],
        ),
      ),
    );
  }

  // @override
  // Widget build(BuildContext context) {
  //
  //   return Scaffold(
  //     appBar: AppBar(),
  //     body: ElevatedButton(
  //       onPressed: () {
  //         ThingFS.collectionOf(widget.selectedGroup).add(thingEdited).then((value) {
  //           print("thing Added");
  //           FlutterShortcuts.pop(context);
  //         }).catchError((error) => print("Failed to add thing: $error"));
  //       },
  //       child: const Text(
  //         "Create thing",
  //       ),
  //     ),
  //   );
  // }

  _saveTask() {
    ThingFS.collectionOf(widget.selectedGroup)
        .add(originalThing.copyWith(
      name: _nameController.text.trim().isNotEmpty ? _nameController.text : "",
      description: _descriptionController.text.trim().isNotEmpty ? _descriptionController.text : "",
      priority: priority,
      durationMin: durationMin,
      durationMax: durationMax,
    ))
        .then((value) {
      print("thing Added");
      FlutterShortcuts.pop(context);
    }).catchError((error) => print("Failed to add thing: $error"));
  }
}
