import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:things/models/user_fs.dart';
import 'package:things/poy/center_column_dynamic_padding.dart';
import 'package:things/theme/custom_theme.dart';
import 'package:things/widgets/group_card.dart';

import 'group_details_page.dart';
import '../models/group_fs.dart';
import '../poy/utils/flutter_shortcuts.dart';

class GroupSelectorPage extends StatefulWidget {
  UserFS user;

  GroupSelectorPage({required this.user, Key? key}) : super(key: key);

  @override
  State<GroupSelectorPage> createState() => _GroupSelectorPageState();
}

class _GroupSelectorPageState extends State<GroupSelectorPage> {

  @override
  Widget build(BuildContext context) {
    print("Building group selector page");

    return Scaffold(
      appBar: AppBar(title: const Text("Select a group")),
      body: CenterColumnDynamicPadding(
        child: StreamBuilder<QuerySnapshot<GroupFS>>(
          stream: GroupFS.getStreamGroupsOfLoggedUser(),
          builder: (BuildContext context, AsyncSnapshot<QuerySnapshot<GroupFS>> groupsSnapshot) {
            if (groupsSnapshot.hasError) {
              return Text('Something went wrong with groups stream: ${groupsSnapshot.error}');
            }

            if (groupsSnapshot.connectionState == ConnectionState.waiting && !groupsSnapshot.hasData) {
              return const Text("Loading groups...");
            }
            List<GroupFS> groupsFS = [];
            if (groupsSnapshot.data!.docs.isNotEmpty) {
              groupsFS = groupsSnapshot.data!.docs.map((DocumentSnapshot document) => document.data()! as GroupFS).toList();
            }

            return ListView(
              children: [

                //TODO: DELETE
                Text(widget.user.selectedGroup ?? "No group selected"),

                ...groupsFS.map((GroupFS group) {
                  return GroupCard(group: group, user: widget.user);
                }),
                const SizedBox(height: CustomTheme.paddingBetweenCards),
                ElevatedButton(
                  onPressed: () => FlutterShortcuts.pushPage(context, GroupDetailsPage(user: widget.user, groupOriginal: null)),
                  child: const Text("Create new group"),
                ),
              ].toList(),
            );
          },
        ),
      ),
    );
  }
}
