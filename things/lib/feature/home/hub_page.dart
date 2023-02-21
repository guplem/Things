import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:things/feature/user/logged_user_provider.dart';
import 'package:things/feature/user/model/user_fs.dart';
import 'package:things/feature/settings/settings_page.dart';
import 'package:things/utils/debug.dart';
import 'package:things/widgets/center_column_dynamic_padding.dart';
import 'package:things/utils/flutter_shortcuts.dart';
import 'package:things/feature/home/things_list.dart';
import 'package:things/utils/extensions/string.dart';

import '../../theme/dynamic_theme.dart';
import '../thing/thing_details_page.dart';

class HubPage extends StatelessWidget {
  HubPage({Key? key}) : super(key: key);

  final CollectionReference usersCollection = FirebaseFirestore.instance.collection('users').withConverter<UserFS>(
        fromFirestore: (snapshot, _) => UserFS.fromJson(snapshot.data()!),
        toFirestore: (dataObj, _) => dataObj.toJson(),
      );

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot<UserFS>>(
      stream: UserFS.loggedUserStream(),
      builder: (BuildContext context, AsyncSnapshot<DocumentSnapshot<UserFS>> loggedUserSnapshot) {
        if (loggedUserSnapshot.connectionState == ConnectionState.waiting) {
          return getHubScaffold(context, const Center(child: Text("Loading users...")));
        }

        if (!loggedUserSnapshot.hasData || !loggedUserSnapshot.data!.exists) {
          Debug.log("User did not exist. Creating a new one");

          usersCollection.doc(FirebaseAuth.instance.currentUser!.uid).set(const UserFS(selectedGroup: ""));

          return getHubScaffold(context, const Center(child: Text('User does not exist yet')));
        }

        if (loggedUserSnapshot.hasError) {
          Debug.log('Something went wrong with user stream: ${loggedUserSnapshot.error}');
          return getHubScaffold(context, Center(child: Text('Something went wrong with user stream: ${loggedUserSnapshot.error}')));
        }

        UserFS loggedUser = loggedUserSnapshot.data!.data()!;
        Debug.log("Streamed update of logged user: ${loggedUser.toJson()}");

        WidgetsBinding.instance.addPostFrameCallback((_) {
          // Reason for delaying with provider:  https://stackoverflow.com/a/73181982/7927429
          Provider.of<LoggedUserProvider>(context, listen: false).setAndNotifyIfUpdated(loggedUser);
          // Every time an update from the user is heart, the data in the FS is checked and updated if necessary using the method UserFS.saveUpdatedLoggedUserAuthDataToFS(context)
          UserFS.saveUpdatedLoggedUserAuthDataToFS(context);
          // Reason for delaying without provider: https://stackoverflow.com/a/59478165/7927429
          DynamicTheme.instance.updateTheme(color: Color(loggedUser.colorSelected), useLightMode: loggedUser.useLightMode, materialVersion: loggedUser.materialVersion);
        });

        return getHubScaffold(
          context,
          CenterColumnDynamicPadding(
            child: Provider.of<LoggedUserProvider>(context).userIsLogged
                ? const ThingsList()
                : const SizedBox
                    .shrink(), // Because the "setAndNotifyIfUpdated" of the logged user occurs at PostFrameCallback, the user is not stored in the provider yet when the build method (of ThingsList) is called
          ),
        );
      },
    );
  }

  getHubScaffold(context, body) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("What is next?"),
        actions: [if (Provider.of<LoggedUserProvider>(context).userIsLogged) IconButton(onPressed: () => FlutterShortcuts.pushPage(context, const SettingsPage()), icon: const Icon(Icons.settings_rounded))],
      ),
      floatingActionButton: (!Provider.of<LoggedUserProvider>(context).userIsLogged || Provider.of<LoggedUserProvider>(context).user.selectedGroup.isNullOrEmpty)
          ? const SizedBox.shrink()
          : FloatingActionButton.extended(
              onPressed: () => FlutterShortcuts.pushPage(context, const ThingDetailsPage(thingOriginal: null, dependenciesBidirectionalOriginal: {},)),
              tooltip: "New thing",
              label: const Text("New thing"),
              icon: const Icon(Icons.add_rounded),
            ),
      body: body,
    );
  }
}
