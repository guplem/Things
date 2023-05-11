import "package:cloud_firestore/cloud_firestore.dart";
import "package:flutter/material.dart";
import "package:things/custom_widgets/library.dart";
import "package:things/feature/group/group_creation.dart";
import "package:things/feature/group/groups_list.dart";
import "package:things/feature/thing/thing_active_preview.dart";
import "package:things/feature/auth/logged_user_provider.dart";
import "package:things/feature/user/model/user_fs.dart";
import "package:things/flutter_essentials/utils/internet_connectivity_provider.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/flutter_essentials/library.dart";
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
          getProvider<InternetConnectivityProvider>(context, listen: true).isConnected ? const Icon(Icons.wifi_rounded) : const Icon(Icons.wifi_off_rounded),
          if (getProvider<LoggedUserProvider>(context, listen: true).userIsLogged) IconButton(onPressed: () => context.router.push(const SettingsRoute()), icon: const Icon(Icons.settings_rounded))
        ],
      ),
      floatingActionButton: (!getProvider<LoggedUserProvider>(context, listen: true).userIsLogged)
          ? const SizedBox.shrink()
          : FloatingActionButton.extended(
              onPressed: () => GroupCreation.openInDialog(context),
              label: Text(localizedText(context).newSomething(localizedText(context).group(1))),
              icon: const Icon(Icons.add_rounded),
            ),
      body: getProvider<LoggedUserProvider>(context, listen: true).userIsLogged
          ? Column(
        crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const ThingActivePreview(),
                const Gap.vertical(),
                TitleSection(localizedText(context).group(2)),
                const GroupsList(),
              ],
            )
          : const SizedBox.shrink(),
    );
  }
}
