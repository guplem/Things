import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:things/models/user_fs.dart';
import 'package:things/poy/center_column_dynamic_padding.dart';

import 'group_details_page.dart';
import '../models/group_fs.dart';
import '../poy/utils/flutter_shortcuts.dart';

class GroupSelectorPage extends StatelessWidget {
  GroupSelectorPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Select a group")),
      body: CenterColumnDynamicPadding(
        child: StreamBuilder<QuerySnapshot<GroupFS>>(
          stream: GroupFS.getStreamGroupsOfLoggedUser(),
          builder: (BuildContext context, AsyncSnapshot<QuerySnapshot<GroupFS>> groupsSnapshot) {
            if (groupsSnapshot.hasError) {
              return Text('Something went wrong with groups stream: ${groupsSnapshot.error}');
            }

            if (groupsSnapshot.connectionState == ConnectionState.waiting) {
              return const Text("Loading groups...");
            }
            List<GroupFS> groupsFS = [];
            if (groupsSnapshot.data!.docs.isNotEmpty) {
              groupsFS = groupsSnapshot.data!.docs.map((DocumentSnapshot document) => document.data()! as GroupFS).toList();
            }

            return ListView(
              children: [
                ...groupsFS.map((GroupFS group) {
                  return ListTile(
                    title: Text(group.name?? ""),
                    subtitle: Text("Members: ${group.members.join(", ")}"),
                    onTap: () {
                      UserFS.updateLoggedUser(UserFS(selectedGroup: group.id ?? ""));
                      FlutterShortcuts.pop(context);
                    },
                  );
                }),
                ElevatedButton(
                  onPressed: () => FlutterShortcuts.pushPage(context, GroupDetailsPage()),
                  child: const Text("Create group"),
                ),
              ].toList(),
            );
          },
        ),
      ),
    );
  }
}
