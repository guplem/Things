import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:things/models/group_fs.dart';
import 'package:things/models/user_fs.dart';
import 'package:things/poy/center_column_dynamic_padding.dart';
import 'package:things/poy/extensions/string_extensions.dart';
import 'package:things/poy/utils/flutter_shortcuts.dart';
import 'package:things/theme/custom_theme.dart';
import 'package:things/widgets/text_form_field_custom.dart';
import 'package:things/widgets/users_of_group.dart';
import 'package:things/widgets/users_of_group_manager.dart';

class GroupDetailsPage extends StatefulWidget {
  const GroupDetailsPage({required this.user, required this.groupOriginal, Key? key}) : super(key: key);

  final GroupFS? groupOriginal;
  final UserFS user;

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
        ? GroupFS(members: [
            /* UserProfileBasicData(id: */ FirebaseAuth.instance.currentUser!.uid /* ) */
          ])
        : widget.groupOriginal!;
    _nameController.addListener(() => setState(() {})); // Para que el botón de guardar se actualice con cualquier actualización del controlador
    _nameController.text = originalGroup.name ?? "";
    _descriptionController.addListener(() => setState(() {})); // Para que el botón de guardar se actualice con cualquier actualización del controlador
    _descriptionController.text = originalGroup.description ?? "";

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text((!isGroupCreation) ? "Group Details" : "Create a new Group"),
        actions: [
          if (!isGroupCreation && widget.user.selectedGroup != originalGroup.id)
            IconButton(icon: const Icon(Icons.delete), onPressed: () => GroupFS.delete(group: widget.groupOriginal!).then((_) => FlutterShortcuts.pop(context))),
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
            UsersOfGroupManager(originalGroup: originalGroup),
            const SizedBox(height: CustomTheme.paddingBetweenCards),
            Visibility(
              visible: isGroupValidated() && widget.user.selectedGroup != originalGroup.id,
              child: ElevatedButton(
                  onPressed: () {
                    _saveGroup().then((value) {
                      return UserFS.saveLoggedUser(widget.user.copyWith(selectedGroup: value!.id)).then((value) {
                        FlutterShortcuts.pop(context);
                        FlutterShortcuts.pop(context);
                      });
                    });
                  },
                  child: isGroupCreation ? const Text("Save and select group") : const Text("Select group")),
            ),
          ],
        ),
      ),
    );
  }

  Future<GroupFS?> _saveGroup() async {
    GroupFS newGroup = originalGroup.copyWith(
      name: _nameController.text.trimAndSetNullIfEmpty(),
      description: _descriptionController.text.trimAndSetNullIfEmpty(),
      //TODO: Members edit and save
    );
    GroupFS? savedGroup = await GroupFS.save(group: newGroup);
    return savedGroup;
  }

  isGroupValidated() {
    return _nameController.text.isNotEmpty || _descriptionController.text.isNotEmpty;
  }
}