import "package:auto_route/auto_route.dart";
import "package:flutter/foundation.dart";
import "package:flutter/material.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/global/widgets/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/module/auth/logged_user_service.dart";
import "package:things/module/group/data/group_fs.dart";
import "package:things/module/group/data/group_repository.dart";
import "package:things/module/group/group_members_feedback.dart";
import "package:things/module/need/data/need_definition.dart";
import "package:things/module/need/needs_manager_editor.dart";
import "package:things/module/user/user_members_editor.dart";
import "package:things/router/app_router.dart";
import "package:things/router/app_router.gr.dart";
import "package:things/theme/app_icons.dart";
import "package:things/theme/theme_custom.dart";

@RoutePage()
class GroupPage extends StatefulWidget {
  const GroupPage({@PathParam("groupId") required this.groupId, super.key});

  final String groupId;

  @override
  State<GroupPage> createState() => _GroupPageState();
}

class _GroupPageState extends State<GroupPage> {
  //ALL THE VALUES OF THE GROUP THAT WILL BE EDITED AND LATER, SAVED:
  // These values don't need ValueNotifiers since they don't directly trigger rebuilds
  String? name;
  String? description;
  Set<String>? members;
  Set<NeedDefinition>? needs;

  // PAGE CONFIGURATION VARIABLES
  final ValueNotifier<bool> savingNotifier = ValueNotifier<bool>(false);
  final ValueNotifier<String?> forbidingSaveErrorNotifier = ValueNotifier<String?>(null);

  /// Whether to show raw JSON data instead of the regular editor UI
  bool _rawMode = false;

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
                  leading: const AppBarBackButton(),
                  title: Text("${localizedText(context).group(1)} ${localizedText(context).details}"),
                  actions: [
                    if (kDebugMode)
                      IconButton(
                        tooltip: _rawMode ? localizedText(context).details : "Raw Data",
                        icon: Icon(_rawMode ? AppIcons.edit : AppIcons.debug),
                        onPressed: () => setState(() => _rawMode = !_rawMode),
                      ),
                    if (savedGroup != null)
                      Builder(
                        builder: (context) {
                          if (savedGroup.members.length <= 1) {
                            return IconButton(
                              tooltip: localizedText(context).delete,
                              icon: const Icon(AppIcons.delete),
                              onPressed: () {
                                // From the server: the Things cache can still be empty after start, and the cached
                                // members can be stale (the rules let any member delete a group).
                                final Future<({int things, bool onlyMember})> preview = GroupRepository().deletionPreview(groupId: savedGroup.id!);
                                final ValueNotifier<bool> deleting = ValueNotifier<bool>(false);
                                showDialog(
                                  context: context,
                                  builder: (context) => FutureBuilder<({int things, bool onlyMember})>(
                                    future: preview,
                                    builder: (BuildContext context, AsyncSnapshot<({int things, bool onlyMember})> snapshot) {
                                      final bool canDelete = snapshot.hasData && snapshot.data!.onlyMember;
                                      return ValueListenableBuilder<bool>(
                                        valueListenable: deleting,
                                        // While a run is in progress, the dialog stays open: a failure is always shown,
                                        // and a second run cannot start.
                                        builder: (BuildContext context, bool isDeleting, Widget? _) => PopScope(
                                          canPop: !isDeleting,
                                          child: AlertDialog(
                                            title: Text(localizedText(context).warning),
                                            content: switch (snapshot) {
                                              AsyncSnapshot<({int things, bool onlyMember})>(hasError: true) => Text(
                                                localizedText(context).couldNotLoadGroupFromServer,
                                              ),
                                              AsyncSnapshot<({int things, bool onlyMember})>(hasData: false) => const LinearProgressIndicator(),
                                              _ when !canDelete => Text(localizedText(context).groupHasOtherMembersNow(savedGroup.nameFormatted)),
                                              _ => Text(localizedText(context).deleteGroupWarning(savedGroup.nameFormatted, snapshot.data!.things)),
                                            },
                                            actions: [
                                              TextButton(
                                                onPressed: isDeleting ? null : () => AppRouter().maybePop(),
                                                child: Text(localizedText(context).cancel),
                                              ),
                                              FilledButton(
                                                onPressed: isDeleting || !canDelete
                                                    ? null
                                                    : () => _delete(context, deleting, savedGroup.nameFormatted),
                                                child: Text(localizedText(context).delete),
                                              ),
                                            ],
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ).then((_) => deleting.dispose());
                              },
                            );
                          } else {
                            return IconButton(
                              tooltip: localizedText(context).abandonGroup,
                              icon: const Icon(AppIcons.leaveGroup),
                              onPressed: () async {
                                final String me = LoggedUserService().userNotifier.value!.id!;
                                try {
                                  await GroupRepository().changeMembers(
                                    groupId: savedGroup.id!,
                                    before: savedGroup.members,
                                    after: savedGroup.members.where((String uid) => uid != me),
                                  );
                                } catch (error) {
                                  // Never let the person believe that they left when the write failed.
                                  if (!context.mounted) return;
                                  GroupMembersFeedback.show(context, localizedText(context).couldNotSaveChange);
                                  return;
                                }
                                AppRouter().replaceAll([const HubRoute()]);
                              },
                            );
                          }
                        },
                      ),
                  ],
                ),
                floatingActionButton: ValueListenableBuilder(
                  valueListenable: forbidingSaveErrorNotifier,
                  builder: (context, forbidingSaveError, _) {
                    return FloatingButtonVisibility(
                      visible: forbidingSaveError == null,
                      child: FloatingActionButton.extended(
                        enableFeedback: !saving,
                        onPressed: saving
                            ? null
                            : () => _save(savedGroup).then((bool saved) {
                                if (saved) AppRouter().maybePopOnNextFrame();
                              }),
                        tooltip: localizedText(context).saveTheMasc(localizedText(context).group(1).toLowerCase()),
                        label: Row(
                          children: [
                            const Icon(AppIcons.save),
                            Text("  ${localizedText(context).save} "),
                          ], // Spaces for proper positioning of icon-text inside the button
                        ),
                      ),
                    );
                  },
                ),
                bodyBuilder: (BuildContext context, ScrollController scrollController) {
                  // Raw mode: Show JSON data for debugging
                  if (_rawMode) {
                    return RawDataView(
                      title: "${localizedText(context).group(1)} Raw Data",
                      data: {
                        "savedGroup": savedGroup?.toMap(),
                        "localEdits": {
                          "name": name,
                          "description": description,
                          "members": members?.toList(),
                          "needs": needs?.map((n) => n.toMap()).toList(),
                        },
                        "hasModifications": _hasModifications(savedGroup),
                        "forbidingSaveError": forbidingSaveErrorNotifier.value,
                      },
                    );
                  }

                  return SingleChildScrollView(
                    controller: scrollController,
                    child: SmartPaddingCenterColumn(
                      child: Column(
                        children: [
                          const Gap.vertical(),
                          DataWidget.inCard(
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
                          DataWidget.inCard(
                            title: localizedText(context).need(2),
                            helpMessage: localizedText(context).needsLongDescription,
                            editor: NeedsManagerEditor(
                              initialValue: savedGroup?.needs,
                              groupId: widget.groupId,
                              onUpdate: (Set<NeedDefinition> newNeeds) {
                                needs = newNeeds;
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
                                  if (forbidingSaveError != null)
                                    Text(
                                      forbidingSaveError,
                                      style: ThemeCustom.textTheme(context).bodySmall?.copyWith(color: ThemeCustom.colorScheme(context).error),
                                    ),
                                  if (forbidingSaveError != null) const Gap.vertical(),
                                  FilledButton(
                                    onPressed: saving || forbidingSaveError != null
                                        ? null
                                        : () => _save(savedGroup).then((bool saved) {
                                            if (saved) AppRouter().maybePopOnNextFrame();
                                          }),
                                    child: Text(localizedText(context).saveTheMasc(localizedText(context).group(1).toLowerCase())),
                                  ),
                                ],
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    );
  }

  // ----------------------------------- //
  // -------------- LOGIC -------------- //
  // ----------------------------------- //

  GroupFS _getUpdated(GroupFS savedGroup) => savedGroup.copyWith(
    name: name ?? savedGroup.name,
    description: description ?? savedGroup.description,
    members: members ?? savedGroup.members,
    needs: needs ?? savedGroup.needs,
  );

  bool _hasModifications(GroupFS? savedGroup) => savedGroup != null && savedGroup != _getUpdated(savedGroup);

  // bool _allowSave(GroupFS? savedGroup) => savedGroup != null && _hasModifications(savedGroup) && _getUpdated(savedGroup).getInvalidErrors(context) == null;

  /// Saves the group with the modifications to the database. Returns false when nothing was saved, so the page stays open.
  Future<bool> _save(GroupFS? savedGroup) async {
    if (savedGroup == null) {
      Debug.logError("Trying to update a group that is null, this probably means that no check for allowed saving was done");
      return false;
    }

    Debug.logWarningIf(
      setForbidingSaveErrorsFor(savedGroup) != null,
      "Trying to save a group not allowed to be saved because of: ${forbidingSaveErrorNotifier.value}",
    );

    GroupFS newGroup = _getUpdated(savedGroup);
    final String? tooMany = GroupMembersFeedback.checkBeforeWrite(context, before: savedGroup.members, after: newGroup.members);
    if (tooMany != null) {
      GroupMembersFeedback.show(context, tooMany);
      return false;
    }

    savingNotifier.value = true;

    try {
      await GroupRepository().saveChanges(before: savedGroup, after: newGroup);
    } catch (error) {
      Debug.logError("Failed to save group ${newGroup.id}: $error");
      // The exit dialog calls this without awaiting it, so the page can already be gone.
      if (!mounted) return false;
      savingNotifier.value = false;
      GroupMembersFeedback.show(context, GroupMembersFeedback.messageForError(context, error, before: savedGroup.members, after: newGroup.members));
      return false;
    }

    // No need to set the savingNotifier to false, since the page will be popped. Setting it to false makes the "SaveBeforeExitWarning" to be shown
    // savingNotifier.value = false;
    return true;
  }

  Future<void> _delete(BuildContext dialogContext, ValueNotifier<bool> deleting, String groupName) async {
    deleting.value = true;
    try {
      await GroupRepository().deleteWithThings(groupId: widget.groupId);
    } catch (error) {
      Debug.logError("Failed to delete group ${widget.groupId}: $error");
      // A closed dialog has disposed `deleting`.
      if (!dialogContext.mounted) return;
      deleting.value = false;
      GroupMembersFeedback.show(
        dialogContext,
        error is GroupHasOtherMembersException
            ? localizedText(dialogContext).groupHasOtherMembersNow(groupName)
            // The group still exists with the Things that are left, so deleting it again finishes the job.
            : localizedText(dialogContext).couldNotDeleteGroup,
      );
      return;
    }
    if (dialogContext.mounted) deleting.value = false;
    // AppRouter().popUntilPoppedRouteWithName(GroupRoute.name);
    // An extra pop is usually needed, but might not always be needed (Only when this page is accessed form another group-related screen like ThingsOfGroupPage)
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
