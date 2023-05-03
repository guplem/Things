import "dart:math";
import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "package:image_stack/image_stack.dart";
import "package:provider/provider.dart";
import "package:things/feature/group/model/group_fs.dart";
import "package:things/feature/user/model/user_fs.dart";
import "package:things/feature/user/logged_user_provider.dart";
import "package:things/feature/user/users_selector.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/theme/theme.dart";
import "package:things/flutter_essentials/library.dart";

class StackImagesUsersOfGroup extends StatefulWidget {
  const StackImagesUsersOfGroup({required this.group, required this.onUpdateUsers, Key? key}) : super(key: key);

  final GroupFS group;
  final void Function(Set<String> finalSelectedUsers) onUpdateUsers;

  @override
  State<StackImagesUsersOfGroup> createState() => _StackImagesUsersOfGroupState();
}

class _StackImagesUsersOfGroupState extends State<StackImagesUsersOfGroup> {
  late GroupFS group;

  @override
  void initState() {
    super.initState();
    group = widget.group;
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<UserFS>>(
      future: UserFS.usersFuture(userIDs: group.members),
      builder: ((BuildContext context, AsyncSnapshot<List<UserFS>> snapshot) {
        if (snapshot.hasData) {
          // PACKAGE: https://pub.dev/packages/image_stack
          return Row(
            //mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              ImageStack.widgets(
                widgetRadius: 40,
                extraCountBorderColor: Theme.of(context).colorScheme.secondary,
                widgetCount: min(5, snapshot.data!.length),
                totalCount: snapshot.data!.length,
                backgroundColor: Colors.transparent,
                widgetBorderWidth: 0,
                widgetBorderColor: Colors.transparent,
                children: getImagesOfUsers(snapshot.data!, context),
              ),
              IconButton(
                  tooltip: localizedText(context).addSomethingToThe(localizedText(context).user(1), localizedText(context).group(1)),
                  onPressed: () {
                    showDialog(
                        context: context,
                        builder: (BuildContext context) {
                          return AlertDialog(
                            content: UsersSelector(
                              excludedFromSearch: [Provider.of<LoggedUserProvider>(context, listen: false).user.id ?? ""],
                              alreadySelectedUsers: snapshot.data!,
                              onSave: (finalSelectedUsers) {
                                // In case the "UserSelector" is reopened, the group would have the same data as the 1st time, so we need to update it
                                setState(() => group = group.copyWith(members: finalSelectedUsers.map((e) => e.id!).toSet()));
                                widget.onUpdateUsers(group.members);
                                context.router.pop();
                              },
                            ),
                          );
                        });
                  },
                  icon: const Icon(Icons.add_rounded)),
            ],
          );
        }
        if (snapshot.hasError) {
          Text("${localizedText(context).error}: ${snapshot.error}");
        }
        if (ConnectionState.waiting == snapshot.connectionState) {
          Text(localizedText(context).loading(localizedText(context).user(group.members.length)));
        }
        return Text(snapshot.connectionState.toString());
      }),
    );
  }

  List<Widget> getImagesOfUsers(List<UserFS> users, BuildContext context) {
    users.sort((a, b) => a.id == Provider.of<LoggedUserProvider>(context, listen: false).user.id ? -1 : 1);
    List<Widget> toReturn = users.map((user) {
      bool isLoggedUser = (user.id == Provider.of<LoggedUserProvider>(context, listen: false).user.id);
      return Tooltip(
        message: user.displayName,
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
        if (widget.user.id != Provider.of<LoggedUserProvider>(context, listen: false).user.id) hovering = true;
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
                    backgroundImage: Image.network(widget.user.photoURL!, fit: BoxFit.fill).image,
                  ))
                : Positioned.fill(child: Icon(Icons.person_rounded, color: Color(widget.user.colorSelected))),
            if (hovering) Positioned.fill(child: Icon(Icons.remove_circle_rounded, color: Theme.of(context).colorScheme.error)),
          ],
        ),
      ),
    );
  }
}
