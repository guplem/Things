import "package:cloud_firestore/cloud_firestore.dart";
import "package:firebase_auth/firebase_auth.dart";
import "package:flutter/material.dart";
import "package:things/feature/thing/thing_creation_editor.dart";
import "package:things/feature/auth/logged_user_provider.dart";
import "package:things/feature/user/model/user_fs.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/feature/hub/things_list.dart";
import "package:things/theme/dynamic_theme.dart";
import "package:things/router/app_router.gr.dart";
import "package:auto_route/auto_route.dart";

@RoutePage()
class HubScreen extends StatelessWidget {
  HubScreen({Key? key}) : super(key: key);

  final CollectionReference usersCollection = FirebaseFirestore.instance.collection("users").withConverter<UserFS>(
        fromFirestore: (snapshot, _) => UserFS.fromJson(snapshot.data()!),
        toFirestore: (dataObj, _) => dataObj.toJson(),
      );

  @override
  Widget build(BuildContext context) {
    return ScaffoldCustom(
      pageTitle: (localizedText(context).appSlogan),
      appBar: AppBar(
        title: Text(localizedText(context).appSlogan),
        actions: [
          if (getProvider<LoggedUserProvider>(context, listen: true).userIsLogged) IconButton(onPressed: () => context.router.push(const SettingsRoute()), icon: const Icon(Icons.settings_rounded))
        ],
      ),
      floatingActionButton: (!getProvider<LoggedUserProvider>(context, listen: true).userIsLogged || getProvider<LoggedUserProvider>(context, listen: true).user.selectedGroup.isNullOrEmpty)
          ? const SizedBox.shrink()
          : FloatingActionButton.extended(
              onPressed: () => ThingCreationEditor.openInDialog(context),
              tooltip: localizedText(context).newSomething(localizedText(context).thing(1)),
              label: Text(localizedText(context).newSomething(localizedText(context).thing(1))),
              icon: const Icon(Icons.add_rounded),
            ),
      body: getProvider<LoggedUserProvider>(context, listen: true).userIsLogged ? const ThingsList() : const SizedBox.shrink(),
    );
  }
}
