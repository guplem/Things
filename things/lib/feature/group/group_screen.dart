import "package:auto_route/auto_route.dart";
import "package:firebase_auth/firebase_auth.dart";
import "package:flutter/material.dart";
import "package:things/custom_widgets/library.dart";
import "package:things/feature/auth/logged_user_provider.dart";
import "package:things/feature/group/model/group_fs.dart";
import "package:things/feature/user/model/user_fs.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/feature/group/group_members_area.dart";

@RoutePage()
class GroupScreen extends StatefulWidget {
  // TODO: FIX WARNING:
  // WARNING => Because [GroupDetailsScreen] has required parameters (user, groupOriginal) that can not be parsed from path,
  // @PathParam() and @QueryParam() annotations will be ignored.
  const GroupScreen({@PathParam("groupId") required this.groupId, required this.group, Key? key}) : super(key: key);

  final GroupFS? group;
  final String? groupId;

  @override
  State<GroupScreen> createState() => _GroupScreenState();
}

class _GroupScreenState extends State<GroupScreen> {
  late bool isGroupCreation;
  late GroupFS originalGroup;

  late String? name, description;
  late Set<String> membersUpdated;

  @override
  void initState() {
    isGroupCreation = widget.group == null;
    originalGroup = isGroupCreation
        ? GroupFS(members: {
            /* UserProfileBasicData(id: */ FirebaseAuth.instance.currentUser!.uid /* ) */
          })
        : widget.group!;
    // _nameController.addListener(() => setState(() {})); // Para que el botón de guardar se actualice con cualquier actualización del controlador
    name = originalGroup.name ?? "";
    // _descriptionController.addListener(() => setState(() {})); // Para que el botón de guardar se actualice con cualquier actualización del controlador
    description = originalGroup.description ?? "";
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
          if (!isGroupCreation && getProvider<LoggedUserProvider>(context, listen: true).user.selectedGroup != originalGroup.id)
            IconButton(
                icon: const Icon(Icons.delete_rounded),
                onPressed: () {
                  GroupFS.delete(groupId: widget.group!.id!);
                  context.router.pop();
                }),
        ],
      ),
      floatingActionButton: Visibility(
        visible: isGroupValidated(),
        child: FloatingActionButton.extended(
          onPressed: () => _saveGroup(),
          tooltip: localizedText(context).saveThe(localizedText(context).group(1).toLowerCase()),
          label: Row(
            children: [const Icon(Icons.save_rounded), Text("  ${localizedText(context).save} ")], // Spaces for proper positioning of icon-text inside the button
          ),
        ),
      ),
      body: Column(
        children: [
          const Gap.vertical(),
          TextFormFieldCustom(onUpdate: (text) => setState(() => name = text), label: localizedText(context).name),
          const Gap.vertical(),
          TextFormFieldCustom(onUpdate: (text) => setState(() => description = text), label: localizedText(context).description),
          const Gap.vertical(),
          GroupMembersArea(originalGroup: originalGroup, onMembersUpdated: (newMembers) => membersUpdated = newMembers),
          const Gap.vertical(),
          Visibility(
            visible: isGroupValidated(),
            child: Align(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  FilledButton(
                      onPressed: () {
                        _saveGroup();
                      },
                      child: Text(localizedText(context).saveSomething(localizedText(context).group(1).toLowerCase()))),
                  Visibility(visible: !originalGroup.id.isNullOrEmpty, child: const Gap.horizontal()),
                  Visibility(
                    visible: !originalGroup.id.isNullOrEmpty,
                    child: OutlinedButton(
                        onPressed: getProvider<LoggedUserProvider>(context, listen: true).user.selectedGroup == originalGroup.id
                            ? null
                            : () {
                                UserFS.updateSelectedGroup(newSelectedGroupId: originalGroup.id!);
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

  void _saveGroup() {
    GroupFS newGroup = originalGroup.copyWith(
      name: name.trimAndSetNullIfEmpty(),
      description: description.trimAndSetNullIfEmpty(),
      members: membersUpdated,
    );
    GroupFS.overrideData(group: newGroup);
    context.router.pop();
  }

  bool isGroupValidated() {
    return !name.isNullOrEmpty || !description.isNullOrEmpty;
  }

  String getTitle(bool isGroupCreation) {
    return isGroupCreation ? localizedText(context).createNew(localizedText(context).group(1)) : "${localizedText(context).group(1)} ${localizedText(context).details}";
  }
}
