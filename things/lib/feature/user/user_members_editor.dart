import "dart:math";
import "package:flutter/material.dart";
import "package:image_stack/image_stack.dart";
import "package:things/custom_widgets/data_widget.dart";
import "package:things/feature/auth/logged_user_provider.dart";
import "package:things/feature/user/data/user_repository.dart";
import "package:things/feature/user/user_icon.dart";
import "package:things/feature/user/users_selector.dart";
import "package:things/feature/user/data/user_fs.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/theme/theme_custom.dart";

class UserMembersEditor extends DataWidget {
  final bool showEditButton;
  final List<String>? hideUsersInPreview;

  const UserMembersEditor({
    required Set<String>? initialValue,
    required Function(Set<String> finalSelectedUsers) onUpdate,
    this.showEditButton = true,
    this.hideUsersInPreview,
    Key? key,
  }) : super(
          key: key,
          onUpdate: onUpdate,
          initialValue: initialValue,
        );

  @override
  State<UserMembersEditor> createState() => _GroupMembersAreaState();
}

class _GroupMembersAreaState extends State<UserMembersEditor> {
  late Set<String>? members;

  List<UserFS> get dummyUsers => List.generate(members == null ? 3 : members!.length - (widget.hideUsersInPreview?.length ?? 0), (index) => UserFS(id: index.toString()));

  @override
  void initState() {
    members = widget.initialValue;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Set<UserFS>>(
      future: UserRepository().fetchMany(documentIds: members ?? {}).future(),
      builder: ((BuildContext context, AsyncSnapshot<Set<UserFS>> snapshot) {
        return ShimmerEffect(
          enabled: !snapshot.hasData || widget.initialValue == null,
          color: ThemeCustom.colorScheme(context).onSurfaceVariant, // Not the ideal way, since the stack of images might be on top of the "GroupCard" or not, it looks weird on "MembersOfGroupField"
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
                              editor: UsersSelector(
                                initialValue: snapshot.data?.toSet() ?? dummyUsers.toSet(),
                                onUpdate: (selectedUsers) {
                                  // In case the "UserSelector" is reopened, the group would have the same data as the 1st time, so we need to update it
                                  setState(() => members = selectedUsers.map((e) => e.id!).toSet());
                                  widget.onUpdate(members);
                                },
                                excludeFromResults: {LoggedUserProvider.instance.user.id ?? ""},
                              ),
                            ),
                    icon: const Icon(Icons.group_add_rounded)),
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
    users.sort((a, b) => a.id == LoggedUserProvider.instance.user.id ? 1 : -1);
    List<Widget> toReturn = users.map((user) => UserIcon(user: user)).toList();
    return toReturn;
  }
}
