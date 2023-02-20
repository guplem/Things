import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:things/feature/group/model/group_fs.dart';
import 'package:things/internet_connectivity_provider.dart';
import 'package:things/feature/user/logged_user_provider.dart';
import 'package:things/feature/user/model/user_fs.dart';
import 'package:things/feature/group/group_selector_page.dart';
import 'package:things/poy/extensions/string_extensions.dart';
import 'package:things/poy/utils/flutter_shortcuts.dart';

class SelectedGroup extends StatelessWidget {
  SelectedGroup({ Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot<GroupFS>>(
      stream: GroupFS.groupStream(groupId: Provider.of<LoggedUserProvider>(context).user.selectedGroup!),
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
            IconButton(onPressed: () => FlutterShortcuts.pushPage(context, GroupSelectorPage()), icon: const Icon(Icons.compare_arrows_rounded)),
            // TODO: Place somewhere else the following lines
            const Spacer(),
            Provider.of<InternetConnectivityProvider>(context, listen: true).isConnected ? const Icon(Icons.wifi_rounded) : const Icon(Icons.wifi_off_rounded),
          ],
        );
      }
    );
  }

}
