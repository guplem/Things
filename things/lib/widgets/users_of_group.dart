import 'dart:math';

import 'package:flutter/material.dart';
import 'package:image_stack/image_stack.dart';
import 'package:provider/provider.dart';
import 'package:things/models/group_fs.dart';
import 'package:things/models/user_fs.dart';
import 'package:things/poy/utils/flutter_shortcuts.dart';
import 'package:things/providers/logged_user_provider.dart';

class UsersOfGroup extends StatelessWidget {
  UsersOfGroup({required this.group, Key? key}) : super(key: key);

  GroupFS group;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<UserFS>>(
      future: UserFS.getUsers(group.members),
      builder: ((BuildContext context, AsyncSnapshot<List<UserFS>> snapshot) {
        if (snapshot.hasData) {
          // PACKAGE: https://pub.dev/packages/image_stack
          return ImageStack.widgets(
            widgetRadius: 40,
            extraCountBorderColor: Theme.of(context).colorScheme.secondary,
            widgetCount: min(5, snapshot.data!.length),
            totalCount: snapshot.data!.length,
            backgroundColor: Colors.transparent,
            widgetBorderWidth: 0,
            widgetBorderColor: Colors.transparent,
            children: getImagesOfUsers(snapshot.data!, context),
          );
        }
        if (snapshot.hasError) {
          Text("ERROR:${snapshot.error}");
        }
        if (ConnectionState.waiting == snapshot.connectionState) {
          const Text("Loading...");
        }
        return Text(snapshot.connectionState.toString());
      }),
    );
  }

  List<Widget> getImagesOfUsers(List<UserFS> users, context) {
    users.sort((a, b) => a.id == Provider.of<LoggedUserProvider>(context, listen: false).user.id ? -1 : 1);
    List<Widget> toReturn = users.map((user) {
      return Tooltip(
        message: user.displayName,
        child: Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Theme.of(context).colorScheme.surfaceVariant,
            border: Border.all(
              color: Color(user.colorSelected),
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
  UserImage({required this.user, Key? key}) : super(key: key);
  UserFS user;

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
            FlutterShortcuts.showAlertDialog(
              context,
              "Are you sure you want to remove ${widget.user.displayName} from the group",
              // TODO: "YES" Action should do something
              actions: {"Yes": () => null /* GroupFS.removeUserFromGroup(widget.user, widget.group) */, "No": null},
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
                : Positioned.fill(child: Icon(Icons.person, color: Color(widget.user.colorSelected))),
            if (hovering) Positioned.fill(child: Icon(Icons.remove_circle_rounded/*Icons.close_rounded*/, color: Theme.of(context).colorScheme.error)),
          ],
        ),
      ),
    );
  }
}
