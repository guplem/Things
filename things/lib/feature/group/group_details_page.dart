import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:things/feature/group/model/group_fs.dart';
import 'package:things/feature/user/model/user_fs.dart';
import 'package:things/poy/widgets/center_column_dynamic_padding.dart';
import 'package:things/poy/extensions/string_extensions.dart';
import 'package:things/poy/utils/debug.dart';
import 'package:things/poy/utils/flutter_shortcuts.dart';
import 'package:things/poy/theme/custom_theme.dart';
import 'package:things/widgets/text_form_field_custom.dart';
import 'package:things/feature/group/members_of_group_field.dart';

class GroupDetailsPage extends StatefulWidget {
  const GroupDetailsPage({required this.user, required this.groupOriginal, Key? key}) : super(key: key);

  final GroupFS? groupOriginal;
  final UserFS user; // TODO: Remove, use provider instead

  @override
  State<GroupDetailsPage> createState() => _GroupDetailsPageState();
}

class _GroupDetailsPageState extends State<GroupDetailsPage> {
  late bool isGroupCreation;
  late GroupFS originalGroup;

  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  late UserFS user;
  late List<String> membersUpdated;

  @override
  void initState() {
    user = widget.user;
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
    membersUpdated = originalGroup.members;

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text((!isGroupCreation) ? "Group Details" : "Create a New Group"),
        actions: [
          if (!isGroupCreation && user.selectedGroup != originalGroup.id)
            IconButton(icon: const Icon(Icons.delete_rounded), onPressed: () => GroupFS.delete(group: widget.groupOriginal!).then((_) => FlutterShortcuts.pop(context))),
        ],
      ),
      floatingActionButton: Visibility(
        visible: isGroupValidated(),
        child: FloatingActionButton.extended(
          onPressed: () => _saveGroup().then((value) => FlutterShortcuts.pop(context)),
          tooltip: 'Save the group',
          label: Row(
            children: const [Icon(Icons.save_rounded), Text('  Save ')], // Spaces for proper positioning of icon-text inside the button
          ),
        ),
      ),
      body: CenterColumnDynamicPadding(
        child: ListView(
          children: [
            const SizedBox(height: CustomTheme.spaceVertical),
            TextFormFieldCustom(controller: _nameController, label: 'Name'),
            const SizedBox(height: CustomTheme.spaceVertical),
            TextFormFieldCustom(controller: _descriptionController, label: 'Description'),
            const SizedBox(height: CustomTheme.spaceVertical),
            MembersOfGroupField(originalGroup: originalGroup, onMembersUpdated: (newMembers) => membersUpdated = newMembers),
            const SizedBox(height: CustomTheme.spaceVertical),
            Visibility(
              visible: isGroupValidated(),
              child: Align(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton(
                        onPressed: () {
                          _saveGroup().then((value) {
                            if (value != null) {
                              if (user.selectedGroup == value.id){
                                FlutterShortcuts.pop(context);
                                return;
                              }
                              setState(() {
                                print("SAVE OF NEW THING COMPLETED. ID: '${value.id}'");
                                originalGroup = value;
                                isGroupCreation = false;
                              });
                            } else {
                              Debug.logError("SAVE OF NEW THING FAILED? Returned 'value' is null");
                              FlutterShortcuts.pop(context);
                            }
                          });
                        },
                        child: const Text("Save group")),
                    Visibility(visible: !originalGroup.id.isNullOrEmpty, child: const SizedBox(width: CustomTheme.spaceVertical)),
                    Visibility(
                      visible: !originalGroup.id.isNullOrEmpty,
                      child: OutlinedButton(
                          onPressed: user.selectedGroup == originalGroup.id
                              ? null
                              : () {
                                  UserFS.saveLoggedUser(user.copyWith(selectedGroup: originalGroup.id), context: context).then((value) {
                                    setState(() => user = value);
                                  });
                                },
                          child: const Text("Select group")),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: CustomTheme.spaceVertical),
          ],
        ),
      ),
    );
  }

  Future<GroupFS?> _saveGroup() async {
    GroupFS newGroup = originalGroup.copyWith(
      name: _nameController.text.trimAndSetNullIfEmpty(),
      description: _descriptionController.text.trimAndSetNullIfEmpty(),
      members: membersUpdated,
    );
    GroupFS? savedGroup = await GroupFS.save(group: newGroup, context: context);
    return savedGroup;
  }

  isGroupValidated() {
    return _nameController.text.isNotEmpty || _descriptionController.text.isNotEmpty;
  }
}
