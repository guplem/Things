import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "package:things/custom_widgets/library.dart";
import "package:things/feature/auth/logged_user_service.dart";
import "package:things/feature/group/data/group_fs.dart";
import "package:things/feature/group/data/group_repository.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/feature/user/user_members_editor.dart";
import "package:things/router/app_router.dart";
import "package:things/router/app_router.gr.dart";

@RoutePage()
class GroupScreen extends StatefulWidget {
  const GroupScreen({@PathParam("groupId") required this.groupId, this.group, super.key});

  final GroupFS? group;
  final String groupId;

  @override
  State<GroupScreen> createState() => _GroupScreenState();
}

class _GroupScreenState extends State<GroupScreen> {
  // WHAT IS CURRENTLY STORED IN THE DATABASE (theoretically)
  GroupFS? savedGroup;

  //ALL THE VALUES OF THE GROUP THAT WILL BE EDITED AND LATER, SAVED:
  String? name;
  String? description;
  late Set<String> members;

  // PAGE CONFIGURATION VARIABLES
  bool saving = false;

  // late GroupFS originalGroup;
  // late String? name, description;
  // late Set<String> membersUpdated;

  @override
  void initState() {
    super.initState();

    // Load resources
    FlutterShortcuts.ensureResourceLoaded<GroupFS?>(
      resourceOriginal: widget.group,
      loadFunction: GroupRepository().fetchSingle([widget.groupId]).future,
      onceLoaded: (GroupFS? groupLoaded) {
        setState(() {
          savedGroup = groupLoaded!;
          name = savedGroup?.name;
          description = savedGroup?.description;
          members = savedGroup?.members ?? {};
          DebugOld.logSuccessDownload("Group loaded: ${savedGroup?.id}");
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return SaveBeforeExitWarning(
      showWarning: hasModifications && !saving,
      allowSave: allowSave,
      onSave: _save,
      currentRouteName: GroupRoute.name,
      scaffold: ScaffoldCustom.scrollable(
        pageTitle: "${localizedText(context).group(1)} ${localizedText(context).details}",
        appBar: AppBar(
          title: Text("${localizedText(context).group(1)} ${localizedText(context).details}"),
          actions: [
            if (savedGroup != null)
              Builder(builder: (context) {
                if (savedGroup!.members.length <= 1) {
                  return IconButton(
                    tooltip: localizedText(context).delete,
                    icon: const Icon(Icons.delete_rounded),
                    onPressed: savedGroup == null
                        ? null
                        : () {
                            showDialog(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: Text(localizedText(context).warning),
                                content: Text(localizedText(context).deleteWarning(savedGroup?.nameFormatted ?? localizedText(context).group(1).toLowerCase())),
                                actions: [
                                  TextButton(
                                    onPressed: () => AppRouter().maybePop(),
                                    child: Text(localizedText(context).cancel),
                                  ),
                                  FilledButton(
                                    onPressed: () => _delete(),
                                    child: Text(localizedText(context).delete),
                                  ),
                                ],
                              ),
                            );
                          },
                  );
                } else {
                  return IconButton(
                    tooltip: localizedText(context).abandonGroup,
                    icon: const Icon(Icons.group_remove_rounded),
                    onPressed: savedGroup == null
                        ? null
                        : () {
                            GroupRepository().updateMembers(groupId: savedGroup!.id!, newMembers: savedGroup!.members.where((element) => element != LoggedUserService().userNotifier.value!.id));
                            AppRouter().replaceAll([const HubRoute()]);
                          },
                  );
                }
              })
          ],
        ),
        floatingActionButton: Visibility(
          visible: allowSave,
          child: FloatingActionButton.extended(
            enableFeedback: !saving,
            onPressed: saving ? null : () => _save().then((_) => AppRouter().maybePopOnNextFrame()),
            tooltip: localizedText(context).saveTheMasc(localizedText(context).group(1).toLowerCase()),
            label: Row(
              children: [const Icon(Icons.save_rounded), Text("  ${localizedText(context).save} ")], // Spaces for proper positioning of icon-text inside the button
            ),
          ),
        ),
        bodyBuilder: (BuildContext context, ScrollController scrollController) {
          return SingleChildScrollView(
            controller: scrollController,
            child: SmartPaddingCenterColumn(
              child: Column(
                children: [
                  const Gap.vertical(),
                  Hero(tag: "group-${widget.groupId}", child: DataWidget.inCard(title: null, editor: TextFormFieldCustom(initialValue: savedGroup?.name, onUpdate: (text) => setState(() => name = text), label: localizedText(context).name))),
                  const Gap.vertical(),
                  DataWidget.inCard(title: null, editor: TextFormFieldCustom(initialValue: savedGroup?.description, onUpdate: (text) => setState(() => description = text), label: localizedText(context).description)),
                  const Gap.vertical(),
                  DataWidget.inCard(title: localizedText(context).member(2), editor: UserMembersEditor(initialValue: members, onUpdate: (newMembers) => setState(() => members = newMembers))),
                  const Gap.vertical(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      FilledButton(
                        onPressed: saving || !allowSave ? null : () => _save().then((_) => AppRouter().maybePopOnNextFrame()),
                        child: Text(localizedText(context).saveTheMasc(localizedText(context).group(1).toLowerCase())),
                      ),
                    ],
                  ),
                  const Gap.vertical(),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

// ----------------------------------- //
// -------------- LOGIC -------------- //
// ----------------------------------- //

  /// Saves the group with the modifications to the database
  Future<void> _save() async {
    DebugOld.logWarning(!canBeSaved, "Group data is invalid, can not be saved.");
    DebugOld.logWarning(!hasModifications, "Group has not been modified, no need to save.");

    setState(() {
      saving = true;
    });

    GroupFS newGroup = getUpdatedGroup()!;
    if (newGroup != savedGroup) GroupRepository().set(objects: {newGroup});

    setState(() {
      saving = false;
      savedGroup = newGroup;
    });
  }

  /// Returns a group with all the modifications applied to it
  GroupFS? getUpdatedGroup() {
    if (savedGroup == null) return null;

    return savedGroup!.copyWith(
      name: name,
      description: description,
      members: members,
    );
  }

  /// Mostly used to enable the click on "save buttons", for example, to determining if the floating action button (FAB) should be visible or not
  bool get allowSave => canBeSaved && hasModifications;

  /// Validation, Checks if a base thing exists and if the data to be saved is valid
  bool get canBeSaved {
    return savedGroup != null && (!name.isNullOrEmpty || !description.isNullOrEmpty);
  }

  /// Check if anything has been modified since the last save
  bool get hasModifications {
    // This condition won't work perfectly if the user is accessing the screen using only the group ids (without a GroupFS object).
    // If so, it will be interpreted as the group having modifications, even if the user didn't change anything.
    GroupFS? newGroup = getUpdatedGroup();
    if (newGroup == null) return false;

    return savedGroup != newGroup;
  }

  /// Soft deletes the thing and pops the page
  void _delete() {
    GroupRepository().deleteHard(documentIds: {widget.groupId});
    // AppRouter().popUntilPoppedRouteWithName(GroupRoute.name);
    // An extra pop is usually needed, but might not always be needed (Only when this page is accessed form another group-related screen like ThingsOfGroupScreen)
    // So... pop all when deleting a group:
    AppRouter().replaceAll([const HubRoute()]);
  }
}
