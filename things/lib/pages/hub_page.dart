import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:things/models/user_fs.dart';
import 'package:things/pages/settings_page.dart';
import 'package:things/poy/center_column_dynamic_padding.dart';
import 'package:things/poy/utils/flutter_shortcuts.dart';
import 'package:things/theme/dynamic_theme.dart';
import 'package:things/views/things_list.dart';
import 'package:things/poy/extensions/string_extensions.dart';

import 'thing_details_page.dart';

class HubPage extends StatelessWidget {
  HubPage({Key? key}) : super(key: key);

  CollectionReference usersCollection = FirebaseFirestore.instance.collection('users').withConverter<UserFS>(
        fromFirestore: (snapshot, _) => UserFS.fromJson(snapshot.data()!),
        toFirestore: (dataObj, _) => dataObj.toJson(),
      );

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot<UserFS>>(
      stream: UserFS.getStreamLoggedUserDocument(),
      builder: (BuildContext context, AsyncSnapshot<DocumentSnapshot<UserFS>> loggedUserSnapshot) {
        if (loggedUserSnapshot.connectionState == ConnectionState.waiting) {
          return getHubScaffold(context, null, const Center(child: Text("Loading users...")));
        }

        if (!loggedUserSnapshot.hasData || !loggedUserSnapshot.data!.exists) {
          print("User did not exist. Creating a new one");

          usersCollection.doc(FirebaseAuth.instance.currentUser!.uid).set(const UserFS(selectedGroup: ""));

          return getHubScaffold(context, null, const Center(child: Text('User does not exist yet')));
        }

        if (loggedUserSnapshot.hasError) {
          print('Something went wrong with user stream: ${loggedUserSnapshot.error}');
          return getHubScaffold(context, null, Center(child: Text('Something went wrong with user stream: ${loggedUserSnapshot.error}')));
        }

        UserFS loggedUser = loggedUserSnapshot.data!.data()!;
        print("Detected update of logged user: ${loggedUser.toJson()}");

        WidgetsBinding.instance.addPostFrameCallback((_) {
          // https://stackoverflow.com/a/59478165/7927429
          DynamicTheme.instance.updateTheme(color: Color(loggedUser.colorSelected), useLightMode: loggedUser.useLightMode, materialVersion: loggedUser.materialVersion);
        });

        return getHubScaffold(
          context,
          loggedUser,
          // LoggedUser(
          //   user: loggedUser,
          //   child:
          CenterColumnDynamicPadding(
            child: ThingsList(loggedUser),
          ),
          // ),
        );
      },
    );
  }

  getHubScaffold(context, UserFS? loggedUser, body) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("What is next?"),
        actions: [if (loggedUser != null) IconButton(onPressed: () => FlutterShortcuts.pushPage(context, SettingsPage(user: loggedUser)), icon: const Icon(Icons.settings))],
      ),
      floatingActionButton: (loggedUser == null || loggedUser.selectedGroup.isNullOrEmpty)
          ? const SizedBox.shrink()
          : FloatingActionButton.extended(
              onPressed: () => FlutterShortcuts.pushPage(context, ThingDetailsPage(user: loggedUser, thingOriginal: null)),
              tooltip: "New thing",
              label: const Text("New thing"),
              icon: const Icon(Icons.add),
            ),
      body: body,
    );
  }
}

// class LoggedUser extends InheritedWidget{
//   final UserFS user;
//
//   const LoggedUser({super.key, required this.user, required super.child});
//
//   static LoggedUser? of(BuildContext context) {
//     // return context.dependOnInheritedWidgetOfExactType<LoggedUser>();
//     final LoggedUser? result = context.dependOnInheritedWidgetOfExactType<LoggedUser>();
//     assert(result != null, 'No LoggedUser InheritedWidget found in context');
//     return result!;
//   }
//
//   @override
//   bool updateShouldNotify(covariant LoggedUser oldWidget) {
//     // return oldWidget.user.compareTo(user) != 0;
//     return oldWidget.user != user;
//   }
// }
