import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:things/models/user_fs.dart';
import 'package:things/poy/center_column_dynamic_padding.dart';
import 'package:things/poy/extensions/string_extensions.dart';
import 'package:things/theme/custom_theme.dart';

import 'group_details_page.dart';
import '../models/group_fs.dart';
import '../poy/utils/flutter_shortcuts.dart';

class GroupSelectorPage extends StatelessWidget {
  GroupSelectorPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Select a group")),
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
                  return Card(
                    elevation: 0, // https://api.flutter.dev/flutter/material/Card-class.html#:~:text=elevated%2C%20filled%20and%20outlined%20types%2C%20as%20described%20in%3A%20https%3A//m3.material.io/components/cards/overview
                    color: Theme.of(context).colorScheme.surfaceVariant,
                    clipBehavior: Clip.antiAlias,
                    margin: const EdgeInsets.all(CustomTheme.cardPaddingBetweenCards / 2), // Because it will have the margin of the next card next to it
                    child: ListTile(
                      contentPadding: CustomTheme.cardInnerPadding,
                      title: group.name != null ? Text(group.name!) : null,
                      subtitle: !group.description.isNullOrEmpty() ? Text(group.description!) : null,
                      onTap: () => FlutterShortcuts.pushPage(context, GroupDetailsPage(groupOriginal: group)),
                    ),
                  );
                }),
                const SizedBox(height: CustomTheme.cardPaddingBetweenCards),
                ElevatedButton(
                  onPressed: () => FlutterShortcuts.pushPage(context, const GroupDetailsPage(groupOriginal: null)),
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
