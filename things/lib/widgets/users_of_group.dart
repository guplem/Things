import 'dart:math';

import 'package:flutter/material.dart';
import 'package:image_stack/image_stack.dart';
import 'package:provider/provider.dart';
import 'package:things/models/group_fs.dart';
import 'package:things/models/user_fs.dart';
import 'package:things/providers/logged_user_provider.dart';

class UsersOfGroup extends StatelessWidget {
  UsersOfGroup({required this.group, Key? key}) : super(key: key);

  GroupFS group;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<UserFS>>(
      future: UserFS.getUsersInGroup(group),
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
          child: user.photoURL != null
              ? CircleAvatar(
            backgroundImage: Image.network(user.photoURL!, fit: BoxFit.fill).image,
          )
              : Icon(Icons.person, color: Color(user.colorSelected)),
        ),
      );
    }).toList();
    return toReturn;
  }

}
