import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "package:things/global/widgets/library.dart";
import "package:things/feature/auth/logged_user_service.dart";
import "package:things/feature/group/data/group_fs.dart";
import "package:things/feature/group/data/group_repository.dart";
import "package:things/feature/user/user_members_editor.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/router/app_router.dart";
import "package:things/router/app_router.gr.dart";
import "package:things/theme/theme_custom.dart";

@RoutePage()
class GroupScreen extends StatefulWidget {
  const GroupScreen({@PathParam("groupId") required this.groupId, super.key});

  final String groupId;

  @override
  State<GroupScreen> createState() => _GroupScreenState();
}

class _GroupScreenState extends State<GroupScreen> {
  //ALL THE VALUES OF THE GROUP THAT WILL BE EDITED AND LATER, SAVED:
  // These values don't need ValueNotifiers since they don't directly trigger rebuilds
  String? name;
  String? description;
  Set<String>? members;

  // PAGE CONFIGURATION VARIABLES
  final ValueNotifier<bool> savingNotifier = ValueNotifier<bool>(false);
  final ValueNotifier<String?> forbidingSaveErrorNotifier = ValueNotifier<String?>(null);

  @override
  void dispose() {
    savingNotifier.dispose();
    forbidingSaveErrorNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<GroupFS?>(
        valueListenable: GroupRepository().get([widget.groupId]).first,
        // savedGroup represents the group that is present/saved in the database
        builder: (BuildContext context, GroupFS? savedGroup, Widget? child) {
          // Every time the savedGroup changes, the forbidingSaveError will be updated
          setForbidingSaveErrorsFor(savedGroup);

          return ValueListenableBuilder<bool>(
              valueListenable: savingNotifier,
              builder: (context, saving, _) {
                return ValueListenableBuilder(
                  valueListenable: forbidingSaveErrorNotifier,
                  builder: (context, forbiddingSaveError, child) {
                    return SaveBeforeExitWarning(
                      showWarning: _hasModifications(savedGroup) && !saving,
                      allowSave: forbiddingSaveError == null,
                      onSave: () => _save(savedGroup),
                      currentRouteName: GroupRoute.name,
                      scaffold: child!,
                    );
                  },
                  child: ScaffoldCustom.scrollable(
                    pageTitle: "${localizedText(context).group(1)} ${localizedText(context).details}",
                    appBar: AppBar(
                      title: Text("${localizedText(context).group(1)} ${localizedText(context).details}"),
                      actions: [
                        if (savedGroup != null)
                          Builder(builder: (context) {
                            if (savedGroup.members.length <= 1) {
                              return IconButton(
                                tooltip: localizedText(context).delete,
                                icon: const Icon(Icons.delete_rounded),
                                onPressed: () {
                                  showDialog(
                                    context: context,
                                    builder: (context) => AlertDialog(
                                      title: Text(localizedText(context).warning),
                                      content: Text(localizedText(context).deleteWarning(savedGroup.nameFormatted)),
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
                                onPressed: () {
                                  GroupRepository().updateMembers(groupId: savedGroup.id!, newMembers: savedGroup.members.where((element) => element != LoggedUserService().userNotifier.value!.id));
                                  AppRouter().replaceAll([const HubRoute()]);
                                },
                              );
                            }
                          })
                      ],
                    ),
                    floatingActionButton: ValueListenableBuilder(
                        valueListenable: forbidingSaveErrorNotifier,
                        builder: (context, forbidingSaveError, _) {
                          return FloatingButtonVisibility(
                            visible: forbidingSaveError == null,
                            child: FloatingActionButton.extended(
                              enableFeedback: !saving,
                              onPressed: saving ? null : () => _save(savedGroup).then((_) => AppRouter().maybePopOnNextFrame()),
                              tooltip: localizedText(context).saveTheMasc(localizedText(context).group(1).toLowerCase()),
                              label: Row(
                                children: [const Icon(Icons.save_rounded), Text("  ${localizedText(context).save} ")], // Spaces for proper positioning of icon-text inside the button
                              ),
                            ),
                          );
                        }),
                    bodyBuilder: (BuildContext context, ScrollController scrollController) {
                      return SingleChildScrollView(
                        controller: scrollController,
                        child: SmartPaddingCenterColumn(
                          child: Column(
                            children: [
                              const Gap.vertical(),
                              Hero(
                                tag: "group-${widget.groupId}",
                                child: DataWidget.inCard(
                                  title: null,
                                  editor: TextFormFieldCustom(
                                    initialValue: savedGroup?.name,
                                    onUpdate: (text) {
                                      name = text;
                                      setForbidingSaveErrorsFor(savedGroup);
                                    },
                                    label: localizedText(context).name,
                                  ),
                                ),
                              ),
                              const Gap.vertical(),
                              DataWidget.inCard(
                                title: null,
                                editor: TextFormFieldCustom(
                                  initialValue: savedGroup?.description,
                                  onUpdate: (text) {
                                    description = text;
                                    setForbidingSaveErrorsFor(savedGroup);
                                  },
                                  label: localizedText(context).description,
                                ),
                              ),
                              const Gap.vertical(),
                              DataWidget.inCard(
                                title: localizedText(context).member(2),
                                editor: UserMembersEditor(
                                  initialValue: savedGroup?.members,
                                  onUpdate: (newMembers) {
                                    members = newMembers;
                                    setForbidingSaveErrorsFor(savedGroup);
                                  },
                                ),
                              ),
                              const Gap.vertical(),
                              const Gap.vertical(),
                              ValueListenableBuilder(
                                  valueListenable: forbidingSaveErrorNotifier,
                                  builder: (context, forbidingSaveError, _) {
                                    return Column(
                                      crossAxisAlignment: CrossAxisAlignment.center,
                                      children: [
                                        if (forbidingSaveError != null) Text(forbidingSaveError, style: ThemeCustom.textTheme(context).bodySmall?.copyWith(color: ThemeCustom.colorScheme(context).error)),
                                        if (forbidingSaveError != null) const Gap.vertical(),
                                        FilledButton(
                                          onPressed: saving || forbidingSaveError != null ? null : () => _save(savedGroup).then((_) => AppRouter().maybePopOnNextFrame()),
                                          child: Text(localizedText(context).saveTheMasc(localizedText(context).group(1).toLowerCase())),
                                        ),
                                      ],
                                    );
                                  }),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                );
              });
        });
  }

// ----------------------------------- //
// -------------- LOGIC -------------- //
// ----------------------------------- //

  GroupFS _getUpdated(GroupFS savedGroup) => savedGroup.copyWith(
        name: name ?? savedGroup.name,
        description: description ?? savedGroup.description,
        members: members ?? savedGroup.members,
      );

  bool _hasModifications(GroupFS? savedGroup) => savedGroup != null && savedGroup != _getUpdated(savedGroup);

  // bool _allowSave(GroupFS? savedGroup) => savedGroup != null && _hasModifications(savedGroup) && _getUpdated(savedGroup).getInvalidErrors(context) == null;

  /// Saves the group with the modifications to the database
  Future<void> _save(GroupFS? savedGroup) async {
    if (savedGroup == null) {
      Debug.logError("Trying to update a group that is null, this probably means that no check for allowed saving was done");
      return;
    }

    Debug.logWarningIf(setForbidingSaveErrorsFor(savedGroup) != null, "Trying to save a group not allowed to be saved because of: ${forbidingSaveErrorNotifier.value}");

    savingNotifier.value = true;

    GroupFS newGroup = _getUpdated(savedGroup);
    await GroupRepository().set(objects: {newGroup});

    // No need to set the savingNotifier to false, since the page will be popped. Setting it to false makes the "SaveBeforeExitWarning" to be shown
    // savingNotifier.value = false;
  }

  void _delete() {
    GroupRepository().deleteHard(documentIds: {widget.groupId});
    // AppRouter().popUntilPoppedRouteWithName(GroupRoute.name);
    // An extra pop is usually needed, but might not always be needed (Only when this page is accessed form another group-related screen like ThingsOfGroupScreen)
    // So... pop all when deleting a group:
    AppRouter().replaceAll([const HubRoute()]);
  }

  // Add this method to validate fields
  String? setForbidingSaveErrorsFor(GroupFS? savedGroup) {
    String? invalidationErrors;

    if (savedGroup == null) invalidationErrors ??= localizedText(context).loading(localizedText(context).group(1));
    if (!_hasModifications(savedGroup)) invalidationErrors ??= localizedText(context).nothingToSave;
    invalidationErrors ??= _getUpdated(savedGroup!).getInvalidErrors(context);

    forbidingSaveErrorNotifier.value = invalidationErrors;
    return invalidationErrors;
  }
}
