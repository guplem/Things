import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:things/models/group_fs.dart';
import 'package:things/models/user_fs.dart';
import 'package:things/poy/center_column_dynamic_padding.dart';
import 'package:things/poy/utils/flutter_shortcuts.dart';
import 'package:things/theme/custom_theme.dart';
import 'package:things/widgets/text_form_field_custom.dart';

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
  const GroupDetailsPage({required this.groupOriginal, Key? key}) : super(key: key);

  final GroupFS? groupOriginal;

  @override
  State<GroupDetailsPage> createState() => _GroupDetailsPageState();
}

class _GroupDetailsPageState extends State<GroupDetailsPage> {
  late final isGroupCreation;
  late final GroupFS originalGroup;

  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  late double priority;
  late Duration durationMin, durationMax;

  @override
  void initState() {
    isGroupCreation = widget.groupOriginal == null;
    originalGroup = isGroupCreation
        ? groupDefaults.getDefaultGroup(members: [
            FirebaseAuth.instance.currentUser!.uid /*, more users.... */
          ])
        : widget.groupOriginal!;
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
        title: Text((!isGroupCreation) ? "Group Details" : "Create a new Group"),
        actions: [
          //TODO: You should not be able to delete the currently selected group. You should switch first
          if (!isGroupCreation) IconButton(icon: Icon(Icons.delete), onPressed: () => GroupFS.delete(group: widget.groupOriginal!).then((_) => FlutterShortcuts.pop(context))),
        ],
      ),
      floatingActionButton: Visibility(
        visible: isGroupValidated(),
        child: FloatingActionButton.extended(
          onPressed: () => _saveGroup().then((value) => FlutterShortcuts.pop(context)),
          tooltip: 'Save the group',
          label: Row(
            children: const [Icon(Icons.save), Text('  Save ')], // Spaces for proper positioning of icon-text inside the button
          ),
        ),
      ),
      body: CenterColumnDynamicPadding(
        child: ListView(
          children: [
            const SizedBox(height: CustomTheme.paddingBetweenCards * 2),
            TextFormFieldCustom(controller: _nameController, label: 'Name'),
            const SizedBox(height: CustomTheme.paddingBetweenCards),
            TextFormFieldCustom(controller: _descriptionController, label: 'Description'),
            const SizedBox(height: CustomTheme.paddingBetweenCards),

            Text("  Members: ${originalGroup.members}", style: Theme.of(context).textTheme.bodySmall), //TODO: Members edit

            const SizedBox(height: CustomTheme.paddingBetweenCards),

            // TODO: Only should be visible if it is not the selected group
            Visibility(
              visible: isGroupValidated(),
              child: ElevatedButton(
                  onPressed: () {
                    _saveGroup().then((value) {
                      print("Group gona be selected: ${value}");
                      return UserFS.updateLoggedUser(UserFS(selectedGroup: value!.id ?? "")).then((value) {
                        FlutterShortcuts.pop(context);
                        FlutterShortcuts.pop(context);
                      });
                    });
                  },
                  child: Text("Select group")),
            ),
          ],
        ),
      ),
    );
  }

  Future<GroupFS?> _saveGroup() async {
    GroupFS newGroup = originalGroup.copyWith(
      name: _nameController.text.trim().isNotEmpty ? _nameController.text : "",
      description: _descriptionController.text.trim().isNotEmpty ? _descriptionController.text : "",
      //TODO: Members
    );
    GroupFS? savedGroup = await GroupFS.save(group: newGroup);
    return savedGroup;
  }

  isGroupValidated() {
    return _nameController.text.isNotEmpty || _descriptionController.text.isNotEmpty;
  }
}
