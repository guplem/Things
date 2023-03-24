import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:things/feature/group/model/group_fs.dart';
import 'package:things/internet_connectivity_provider.dart';
import 'package:things/feature/user/logged_user_provider.dart';
import 'package:things/feature/group/group_selector_page.dart';
import 'package:things/l10n/wrapper.dart';
import 'package:things/theme/theme.dart';
import 'package:things/utils/extensions/string.dart';
import 'package:things/utils/flutter_shortcuts.dart';

class SelectedGroup extends StatelessWidget {
  const SelectedGroup({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DocumentSnapshot<GroupFS>>(
        stream: GroupFS.groupStream(groupId: Provider.of<LoggedUserProvider>(context).user.selectedGroup!),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('${localizedText(context).somethingWentWrongWith("groups stream:")} ${snapshot.error}'));
          }
          if (snapshot.connectionState == ConnectionState.waiting && !snapshot.hasData) {
            return Text(localizedText(context).loading(localizedText(context).group(1)));
          }
          if (!snapshot.hasData || snapshot.data == null) {
            return Center(child: Text(localizedText(context).noSomethingExist(localizedText(context).group(2).toLowerCase())));
          }
          GroupFS? group = snapshot.data?.data();
          return Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(group?.name?.capitalizeFirstLetter() ?? (group?.description ?? (group == null ? "Null ${localizedText(context).group(1)}" : "${localizedText(context).group(1)} ${localizedText(context).withoutName.toLowerCase()} ${localizedText(context).nor} ${localizedText(context).description.toLowerCase()}")),
                  style: ThemeCustom.textTheme(context).titleLarge),
              IconButton(onPressed: () => FlutterShortcuts.pushPage(context, const GroupSelectorPage()), icon: const Icon(Icons.compare_arrows_rounded)),
              // TODO: Place somewhere else the following lines
              const Spacer(),
              Provider.of<InternetConnectivityProvider>(context, listen: true).isConnected ? const Icon(Icons.wifi_rounded) : const Icon(Icons.wifi_off_rounded),
            ],
          );
        });
  }
}
