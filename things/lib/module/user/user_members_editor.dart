import "dart:math";

import "package:flutter/material.dart";
import "package:image_stack/image_stack.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/global/widgets/data_widget.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/module/auth/logged_user_service.dart";
import "package:things/module/user/data/user_fs.dart";
import "package:things/module/user/data/user_repository.dart";
import "package:things/module/user/user_icon.dart";
import "package:things/module/user/users_selector.dart";
import "package:things/theme/app_icons.dart";
import "package:things/theme/theme_custom.dart";

class UserMembersEditor extends DataWidget<Set<String>?, Set<String>> {
  final bool showEditButton;
  final List<String>? hideUsersInPreview;
  final bool forbidInteractionWithLoggedUser;

  const UserMembersEditor({
    required super.initialValue,
    required super.onUpdate,
    this.showEditButton = true,
    this.hideUsersInPreview,
    this.forbidInteractionWithLoggedUser = true,
    super.key,
  });

  @override
  State<UserMembersEditor> createState() => _GroupMembersAreaState();
}

class _GroupMembersAreaState extends State<UserMembersEditor> {
  late Set<String>? members;
  bool _hasUserEdited = false; // Add this to track user edits

  List<UserFS> get dummyUsers =>
      List.generate(members == null ? 3 : members!.length - (widget.hideUsersInPreview?.length ?? 0), (index) => UserFS(id: index.toString()));

  @override
  void initState() {
    super.initState();
    members = widget.initialValue != null ? Set<String>.from(widget.initialValue!) : null;
  }

  @override
  void didUpdateWidget(covariant UserMembersEditor oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Only update if user hasn't edited and the initial value changed
    if (!_hasUserEdited && oldWidget.initialValue != widget.initialValue) {
      members = widget.initialValue != null ? Set<String>.from(widget.initialValue!) : null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Set<UserFS>>(
      stream: UserRepository().publicProfilesStream(userIds: members ?? {}),
      builder: ((BuildContext context, AsyncSnapshot<Set<UserFS>> snapshot) {
        return ShimmerEffect(
          enabled: !snapshot.hasData || widget.initialValue == null,
          color: ThemeCustom.colorScheme(
            context,
          ).onSurfaceVariant, // Not the ideal way, since the stack of images might be on top of the "GroupCard" or not, it looks weird on "MembersOfGroupField"
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            // mainAxisSize: MainAxisSize.min,
            children: [
              // PACKAGE: https://pub.dev/packages/image_stack
              ImageStack.widgets(
                widgetRadius: 40,
                extraCountBorderColor: Theme.of(context).colorScheme.secondary,
                widgetCount: min(5, snapshot.data?.length ?? dummyUsers.length),
                totalCount: snapshot.data == null ? dummyUsers.length : snapshot.data!.length - (widget.hideUsersInPreview?.length ?? 0),
                backgroundColor: Colors.transparent,
                widgetBorderWidth: 0,
                widgetBorderColor: Colors.transparent,
                children: getImagesOfUsers((snapshot.data ?? dummyUsers).toList(), context),
              ),
              if (widget.showEditButton)
                IconButton(
                  tooltip: localizedText(context).addSomethingToTheGroup("", localizedText(context).user(1).toLowerCase()).trim(),
                  onPressed: !snapshot.hasData
                      ? null
                      : () => DataWidget.inPopup(
                          context,
                          title: localizedText(context).whoAreYouMissing,
                          editor: (BuildContext dialogContext) => UsersSelector(
                            initialValue: snapshot.data?.toSet() ?? dummyUsers.toSet(),
                            onUpdate: (selectedUsers) {
                              setState(() {
                                members = selectedUsers.map((e) => e.id!).toSet();
                                _hasUserEdited = true;
                                widget.onUpdate(members!);
                              });
                            },
                            usersThatCannotBeInteractedWith: widget.forbidInteractionWithLoggedUser
                                ? (LoggedUserService().userNotifier.value?.id != null ? {LoggedUserService().userNotifier.value!.id!} : {})
                                : {},
                          ),
                        ),
                  icon: const Icon(AppIcons.addMembers),
                ),
            ],
          ),
        );
      }),
    );
  }

  List<Widget> getImagesOfUsers(List<UserFS> users, BuildContext context) {
    if (widget.hideUsersInPreview != null) {
      users.removeWhere((element) => widget.hideUsersInPreview!.contains(element.id));
    }
    users.sort((a, b) => a.id == LoggedUserService().userNotifier.value!.id ? 1 : -1);
    List<Widget> toReturn = users.map((user) => UserIcon(user: user)).toList();
    return toReturn;
  }
}
