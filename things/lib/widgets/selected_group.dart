import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:things/models/group_fs.dart';
import 'package:things/models/user_fs.dart';
import 'package:things/pages/group_selector_page.dart';
import 'package:things/poy/extensions/string_extensions.dart';
import 'package:things/poy/utils/flutter_shortcuts.dart';

class SelectedGroup extends StatelessWidget {
  UserFS user;

  SelectedGroup({required this.user, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot<GroupFS>>(
      stream: GroupFS.getStreamOfGroup(groupId: user.selectedGroup!),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text('Something went wrong with group stream: ${snapshot.error}'));
        }
        if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
          return const Text("Loading group...");
        }
        if (!snapshot.hasData || snapshot.data == null) {
          return const Center(child: Text("No group yet"));
        }
        GroupFS? group = snapshot.data?.data();
        return Row(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(group?.name?.capitalizeFirstLetter() ?? (group?.description?? (group == null ? "Null group" : "Group with no name or description") ), style: Theme.of(context).textTheme.headline6),
            IconButton(onPressed: () => FlutterShortcuts.pushPage(context, GroupSelectorPage(user: user)), icon: const Icon(Icons.compare_arrows)),
          ],
        );
      }
    );
  }

}
