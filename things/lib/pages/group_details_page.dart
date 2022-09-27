import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:things/models/group_fs.dart';
import 'package:things/models/user_fs.dart';
import 'package:things/poy/center_column_dynamic_padding.dart';
import 'package:things/poy/utils/flutter_shortcuts.dart';
import 'package:things/theme/custom_theme.dart';
import 'package:things/widgets/TextFormFieldCustom.dart';

// class GroupDetailsPage extends StatelessWidget {
//   const GroupDetailsPage({Key? key}) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//
//     return Scaffold(
//       appBar: AppBar(),
//       body: ElevatedButton(
//         onPressed: () {
//           GroupFS.collection.add(GroupFS(name: "Group created from app", members: [FirebaseAuth.instance.currentUser!.uid /*, more users.... */])).then((value) {
//             print("Group Added");
//             UserFS.updateLoggedUser(UserFS(selectedGroup: value.id)); // TODO: Change from simply the ID to s "json" with the Id and, at least, the name (basic information)
//             FlutterShortcuts.pop(context);
//           }).catchError((error) => print("Failed to add group: $error"));
//         },
//         child: const Text(
//           "Add new group",
//         ),
//       ),
//     );
//   }
// }

class GroupDetailsPage extends StatefulWidget {
  const GroupDetailsPage({this.groupOriginal, Key? key}) : super(key: key);

  final GroupFS? groupOriginal;

  @override
  State<GroupDetailsPage> createState() => _GroupDetailsPageState();
}

class _GroupDetailsPageState extends State<GroupDetailsPage> {
  late final isTaskCreation;
  late final GroupFS originalGroup;

  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  late double priority;
  late Duration durationMin, durationMax;

  @override
  void initState() {
    isTaskCreation = widget.groupOriginal == null;
    originalGroup = isTaskCreation ? groupDefaults.getDefaultGroup(members: [FirebaseAuth.instance.currentUser!.uid /*, more users.... */]) : widget.groupOriginal!;
    _nameController.addListener(() => setState(() {})); // Para que el botón de guardar se actualice con cualquier actualización del controlador
    _nameController.text = groupDefaults.getNameOrDefault(originalGroup);
    _descriptionController.addListener(() => setState(() {})); // Para que el botón de guardar se actualice con cualquier actualización del controlador
    _descriptionController.text = groupDefaults.getDescriptionOrDefault(originalGroup);

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text((!isTaskCreation) ? "Group Details" : "Create a new Group"),
      ),
      floatingActionButton: Visibility(
        visible: _nameController.text.isNotEmpty || _descriptionController.text.isNotEmpty,
        child: FloatingActionButton.extended(
          onPressed: () => _saveTask(),
          tooltip: 'Save the group',
          label: Row(
            children: const [Icon(Icons.save), Text('  Save ')], // Spaces for proper positioning of icon-text inside the button
          ),
        ),
      ),
      body: CenterColumnDynamicPadding(
        child: ListView(
          children: [
            const SizedBox(height: CustomTheme.cardPaddingBetweenCards * 2),
            TextFormFieldCustom(controller: _nameController, label: 'Name'),
            const SizedBox(height: CustomTheme.cardPaddingBetweenCards),
            TextFormFieldCustom(controller: _descriptionController, label: 'Description'),
            //TODO: Members
          ],
        ),
      ),
    );
  }

  _saveTask() {
    GroupFS newGroup = originalGroup.copyWith(
      name: _nameController.text.trim().isNotEmpty ? _nameController.text : "",
      description: _descriptionController.text.trim().isNotEmpty ? _descriptionController.text : "",
      //TODO: Members
    );
    GroupFS.save(group: newGroup).then((value) => FlutterShortcuts.pop(context));
  }
}

