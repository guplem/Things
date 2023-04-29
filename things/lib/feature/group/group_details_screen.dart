import 'package:auto_route/auto_route.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:things/custom_widgets/scaffold.dart';
import 'package:things/feature/group/model/group_fs.dart';
import 'package:things/feature/user/model/user_fs.dart';
import 'package:things/l10n/wrapper.dart';
import 'package:things/utils/extensions/string.dart';
import 'package:things/widgets/gap.dart';
import 'package:things/widgets/text_form_field_custom.dart';
import 'package:things/feature/group/members_of_group_field.dart';
import 'package:things/utils/debug.dart';

@RoutePage()
class GroupDetailsScreen extends StatefulWidget {
  // TODO: FIX WARNING:
  // WARNING => Because [GroupDetailsScreen] has required parameters (user, groupOriginal) that can not be parsed from path,
  // @PathParam() and @QueryParam() annotations will be ignored.
  const GroupDetailsScreen({required this.user, @PathParam("groupId") required this.groupId, required this.groupOriginal, Key? key}) : super(key: key);

  final GroupFS? groupOriginal;
  final UserFS user; // TODO: Remove, use provider instead
  final String? groupId;

  @override
  State<GroupDetailsScreen> createState() => _GroupDetailsScreenState();
}

class _GroupDetailsScreenState extends State<GroupDetailsScreen> {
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
    return ScaffoldCustom(
      pageTitle: getTitle(isGroupCreation),
      appBar: AppBar(
        title: Text(getTitle(isGroupCreation)),
        actions: [
          if (!isGroupCreation && user.selectedGroup != originalGroup.id)
            IconButton(icon: const Icon(Icons.delete_rounded), onPressed: () => GroupFS.delete(group: widget.groupOriginal!).then((_) => context.router.pop())),
        ],
      ),
      floatingActionButton: Visibility(
        visible: isGroupValidated(),
        child: FloatingActionButton.extended(
          onPressed: () => _saveGroup().then((value) => context.router.pop()),
          tooltip: localizedText(context).saveThe(localizedText(context).group(1).toLowerCase()),
          label: Row(
            children: [const Icon(Icons.save_rounded), Text('  ${localizedText(context).save} ')], // Spaces for proper positioning of icon-text inside the button
          ),
        ),
      ),
      body: Column(
        children: [
          const Gap.vertical(),
          TextFormFieldCustom(controller: _nameController, label: localizedText(context).name),
          const Gap.vertical(),
          TextFormFieldCustom(controller: _descriptionController, label: localizedText(context).description),
          const Gap.vertical(),
          MembersOfGroupField(originalGroup: originalGroup, onMembersUpdated: (newMembers) => membersUpdated = newMembers),
          const Gap.vertical(),
          Visibility(
            visible: isGroupValidated(),
            child: Align(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  FilledButton(
                      onPressed: () {
                        _saveGroup().then((value) {
                          if (value != null) {
                            if (user.selectedGroup == value.id) {
                              context.router.pop();
                              return;
                            }
                            setState(() {
                              Debug.logSuccessUpload("Save of group completed. ID: '${value.id}'");
                              originalGroup = value;
                              isGroupCreation = false;
                            });
                          } else {
                            Debug.logError("Save of new group seems to have failed. Returned 'value' is null.");
                            context.router.pop();
                          }
                        });
                      },
                      child: Text(localizedText(context).saveSomething(localizedText(context).group(1).toLowerCase()))),
                  Visibility(visible: !originalGroup.id.isNullOrEmpty, child: const Gap.horizontal()),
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
                        child: Text(localizedText(context).selectSomething(localizedText(context).group(1).toLowerCase()))),
                  ),
                ],
              ),
            ),
          ),
          const Gap.vertical(),
        ],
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

  String getTitle(bool isGroupCreation) {
    return isGroupCreation ? localizedText(context).createNew(localizedText(context).group(1)) : "${localizedText(context).group(1)} ${localizedText(context).details}";
  }
}
