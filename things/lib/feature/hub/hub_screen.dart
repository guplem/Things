import "package:cloud_firestore/cloud_firestore.dart";
import "package:firebase_auth/firebase_auth.dart";
import "package:flutter/material.dart";
import "package:provider/provider.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/feature/thing/thing_creation.dart";
import "package:things/feature/user/logged_user_provider.dart";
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
    return StreamBuilder<DocumentSnapshot<UserFS>>(
      stream: UserFS.loggedUserStream(),
      builder: (BuildContext context, AsyncSnapshot<DocumentSnapshot<UserFS>> loggedUserSnapshot) {
        if (loggedUserSnapshot.connectionState == ConnectionState.waiting) {
          return getHubScaffold(context, Center(child: Text(localizedText(context).loading("${localizedText(context).loggedIn} ${localizedText(context).user(1)}"))));
        }

        if (!loggedUserSnapshot.hasData || !loggedUserSnapshot.data!.exists) {
          Debug.log("User did not exist. Creating a new one");

          usersCollection.doc(FirebaseAuth.instance.currentUser!.uid).set(const UserFS(selectedGroup: ""));

          return getHubScaffold(context, const Center(child: Text("Unexpected error: User does not exist yet")));
        }

        if (loggedUserSnapshot.hasError) {
          Debug.logError("Something went wrong with user stream: ${loggedUserSnapshot.error}");
          return getHubScaffold(context, Center(child: Text('${localizedText(context).somethingWentWrongWith("logged user stream: ")} ${loggedUserSnapshot.error}')));
        }

        UserFS loggedUser = loggedUserSnapshot.data!.data()!;
        Debug.logSuccessDownload(
          "Fetched update of logged user via stream: ${loggedUser.toJson()}",
        );

        WidgetsBinding.instance.addPostFrameCallback((_) {
          // Reason for delaying with provider:  https://stackoverflow.com/a/73181982/7927429
          Provider.of<LoggedUserProvider>(context, listen: false).setAndNotifyIfUpdated(loggedUser);
          // Every time an update from the user is heart, the data in the FS is checked and updated if necessary using the method UserFS.saveUpdatedLoggedUserAuthDataToFS(context)
          UserFS.saveLocalUpdatesOfLoggedUser(context);
          // Reason for delaying without provider: https://stackoverflow.com/a/59478165/7927429
          DynamicTheme.instance.updateTheme(
              color: Color(loggedUser.colorSelected),
              themeMode: loggedUser.useLightMode == null ? ThemeMode.system : (loggedUser.useLightMode! ? ThemeMode.light : ThemeMode.dark),
              materialVersion: loggedUser.materialVersion);
        });

        return getHubScaffold(
          context,
          Provider.of<LoggedUserProvider>(context).userIsLogged ? const ThingsList() : const SizedBox.shrink(),
        );
      },
    );
  }

  ScaffoldCustom getHubScaffold(BuildContext context, Widget? body) {
    return ScaffoldCustom(
      pageTitle: (localizedText(context).appSlogan),
      appBar: AppBar(
        title: Text(localizedText(context).appSlogan),
        actions: [if (Provider.of<LoggedUserProvider>(context).userIsLogged) IconButton(onPressed: () => context.router.push(const SettingsRoute()), icon: const Icon(Icons.settings_rounded))],
      ),
      floatingActionButton: (!Provider.of<LoggedUserProvider>(context).userIsLogged || Provider.of<LoggedUserProvider>(context).user.selectedGroup.isNullOrEmpty)
          ? const SizedBox.shrink()
          : FloatingActionButton.extended(
              onPressed: () {
                // context.router.push(ThingDetailsRoute(thingId: null, groupId: Provider.of<LoggedUserProvider>(context, listen: false).user.selectedGroup!));
                ThingCreation.openInDialog(context);
                // void openDialog(BuildContext context) {
                //   showDialog<void>(
                //     context: context,
                //     builder: (context) => AlertDialog(
                //       title: Text(localizedText(context).createNew(localizedText(context).thing(1))),
                //       content: ThingCreation(
                //         onCancel: () => context.router.pop(),
                //         onCreation: (Future<ThingFS> thingFuture) async {
                //           ThingFS thing = await thingFuture;
                //           if (context.mounted) context.router.pop();
                //           if (context.mounted) context.router.push(ThingDetailsRoute(thingId: thing.id!, groupId: thing.groupId, thing: thing));
                //         },
                //       ),
                //     ),
                //   );
                // }
              },
              tooltip: localizedText(context).newSomething(localizedText(context).thing(1)),
              label: Text(localizedText(context).newSomething(localizedText(context).thing(1))),
              icon: const Icon(Icons.add_rounded),
            ),
      body: body,
    );
  }
}
