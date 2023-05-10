import "dart:math";
import "package:flutter/material.dart";
import "package:image_stack/image_stack.dart";
import "package:things/data_widget.dart";
import "package:things/feature/auth/logged_user_provider.dart";
import "package:things/feature/user/users_selector_searcher.dart";
import "package:things/feature/user/model/user_fs.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/theme/theme.dart";

class MembersEditor extends DataWidget {
  const MembersEditor({
    required Set<String>? initialValue,
    required Function(Set<String> finalSelectedUsers) onUpdate,
    Key? key,
  }) : super(
          key: key,
          onUpdate: onUpdate,
          initialValue: initialValue,
        );

  @override
  State<MembersEditor> createState() => _GroupMembersAreaState();
}

class _GroupMembersAreaState extends State<MembersEditor> {
  late Set<String> members;
  final Set<UserFS> dummyUsers = {const UserFS(id: "1"), const UserFS(id: "2"), const UserFS(id: "3")};

  @override
  void initState() {
    members = widget.initialValue ?? /* Placeholder */ {};
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<UserFS>>(
      future: UserFS.usersFuture(userIDs: members),
      builder: ((BuildContext context, AsyncSnapshot<List<UserFS>> snapshot) {
        // if (snapshot.hasError) {
        //   Text("${localizedText(context).error}: ${snapshot.error}");
        // }

        // PACKAGE: https://pub.dev/packages/image_stack
        return ShimmerEffect(
          enabled: !snapshot.hasData || widget.initialValue == null,
          color: ThemeCustom.colorScheme(context).onSurfaceVariant, // Not the ideal way, since the stack of images might be on top of the "GroupCard" or not, it looks weird on "MembersOfGroupField"
          child: Row(
            //mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              ImageStack.widgets(
                widgetRadius: 40,
                extraCountBorderColor: Theme.of(context).colorScheme.secondary,
                widgetCount: min(5, snapshot.data?.length ?? dummyUsers.length),
                totalCount: snapshot.data?.length ?? dummyUsers.length,
                backgroundColor: Colors.transparent,
                widgetBorderWidth: 0,
                widgetBorderColor: Colors.transparent,
                children: getImagesOfUsers((snapshot.data ?? dummyUsers).toList(), context),
              ),
              IconButton(
                  tooltip: localizedText(context).addSomethingToThe(localizedText(context).user(1), localizedText(context).group(1)),
                  onPressed: !snapshot.hasData
                      ? null
                      : () => DataWidget.inPopup(
                            context,
                            title: localizedText(context).whoAreYouMissing,
                            searcher: UsersSelector(
                              initialValue: snapshot.data?.toSet() ?? dummyUsers,
                              onUpdate: (selectedUsers) {
                                // In case the "UserSelector" is reopened, the group would have the same data as the 1st time, so we need to update it
                                setState(() => members = selectedUsers.map((e) => e.id!).toSet());
                                widget.onUpdate(members);
                              },
                              excludeFromSearch: {LoggedUserProvider.instance.user.id ?? ""},
                            ),
                          ),
                  // showDialog(
                  //     context: context,
                  //     builder: (BuildContext context) {
                  // return AlertDialog(
                  //   content: OldSearcher(
                  //     excludedFromSearch: {LoggedUserProvider.instance.user.id ?? ""},
                  //     alreadySelectedUsers: snapshot.data?.toSet() ?? dummyUsers,
                  //     onSave: (finalSelectedUsers) {
                  //       // In case the "UserSelector" is reopened, the group would have the same data as the 1st time, so we need to update it
                  //       setState(() => members = finalSelectedUsers.map((e) => e.id!).toSet());
                  //       widget.onUpdate(finalSelectedUsers);
                  //       // context.router.pop(); // Pop the dialog
                  //     },
                  //   ),
                  // );
                  // });

                  icon: const Icon(Icons.add_rounded)),
            ],
          ),
        );
      }),
    );
  }

  List<Widget> getImagesOfUsers(List<UserFS> users, BuildContext context) {
    users.sort((a, b) => a.id == LoggedUserProvider.instance.user.id ? -1 : 1);
    List<Widget> toReturn = users.map((user) {
      bool isLoggedUser = (user.id == LoggedUserProvider.instance.user.id);
      return Tooltip(
        message: user.displayName ?? "",
        child: Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Theme.of(context).colorScheme.surfaceVariant,
            border: Border.all(
              color: !isLoggedUser ? Color(user.colorSelected) : ThemeCustom.colorScheme(context).primary,
              width: 2.5,
            ),
          ),
          child: UserImage(user: user),
        ),
      );
    }).toList();
    return toReturn;
  }
}

/////////////////////////

class UserImage extends StatefulWidget {
  const UserImage({required this.user, Key? key}) : super(key: key);
  final UserFS user;

  @override
  State<UserImage> createState() => _UserImageState();
}

class _UserImageState extends State<UserImage> {
  bool hovering = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: hovering ? SystemMouseCursors.click : SystemMouseCursors.basic,
      onEnter: (_) => setState(() {
        if (widget.user.id != LoggedUserProvider.instance.user.id) hovering = true;
      }),
      onExit: (_) => setState(() => hovering = false),
      child: GestureDetector(
        onTap: () {
          if (hovering) {
            FlutterShortcuts.showSimpleAlertDialog(
              context,
              localizedText(context).removalConfirmation(localizedText(context).group(1), widget.user.displayName ?? ""),
              // TODO: "YES" Action should do something
              actions: {localizedText(context).yes: () => {} /* GroupFS.removeUserFromGroup(widget.user, group) */, localizedText(context).no: null},
            );
          }
        },
        child: Stack(
          children: [
            widget.user.photoURL != null
                ? Positioned.fill(
                    child: CircleAvatar(
                    backgroundColor: widget.user.photoURL != null ? null : ThemeCustom.colorScheme(context).primary,
                    backgroundImage: widget.user.photoURL == null ? null : Image.network(widget.user.photoURL!, fit: BoxFit.fill).image,
                  ))
                : Positioned.fill(child: Icon(Icons.person_rounded, color: Color(widget.user.colorSelected))),
            if (hovering) Positioned.fill(child: Icon(Icons.remove_circle_rounded, color: Theme.of(context).colorScheme.error)),
          ],
        ),
      ),
    );
  }
}
