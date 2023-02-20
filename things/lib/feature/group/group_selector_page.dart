import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:things/feature/user/logged_user_provider.dart';
import 'package:things/feature/user/model/user_fs.dart';
import 'package:things/poy/widgets/center_column_dynamic_padding.dart';
import 'package:things/poy/theme/custom_theme.dart';
import 'package:things/feature/group/group_card.dart';

import 'group_details_page.dart';
import 'model/group_fs.dart';
import '../../poy/utils/flutter_shortcuts.dart';

class GroupSelectorPage extends StatefulWidget {
  GroupSelectorPage({Key? key}) : super(key: key);

  @override
  State<GroupSelectorPage> createState() => _GroupSelectorPageState();
}

class _GroupSelectorPageState extends State<GroupSelectorPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Select a group")),
      body: CenterColumnDynamicPadding(
        child: StreamBuilder<QuerySnapshot<GroupFS>>(
          stream: GroupFS.groupsOfLoggedUserStream(),
          builder: (BuildContext context, AsyncSnapshot<QuerySnapshot<GroupFS>> groupsSnapshot) {
            if (groupsSnapshot.hasError) {
              return Text('Something went wrong with groups stream: ${groupsSnapshot.error}');
            }

            if (groupsSnapshot.connectionState == ConnectionState.waiting && !groupsSnapshot.hasData) {
              return const Text("Loading groups...");
            }
            List<GroupFS> groupsFS = [];
            if (groupsSnapshot.data?.docs.isNotEmpty ?? false) {
              groupsFS = groupsSnapshot.data!.docs.map((DocumentSnapshot document) => document.data()! as GroupFS).toList();
            }

            return ListView(
              children: [
                const SizedBox(height: CustomTheme.spaceVertical),
                ...groupsFS.map((GroupFS group) {
                  return GroupCard(group: group);
                }),
                const SizedBox(height: CustomTheme.spaceVertical),
                Align(
                  child: ElevatedButton(
                    onPressed: () => FlutterShortcuts.pushPage(context, GroupDetailsPage(user: Provider.of<LoggedUserProvider>(context, listen: false).user, groupOriginal: null)),
                    child: const Text("Create new group"),
                  ),
                ),
                const SizedBox(height: CustomTheme.spaceVertical),
              ].toList(),
            );
          },
        ),
      ),
    );
  }
}
