import "package:auto_route/auto_route.dart";
import "package:cloud_firestore/cloud_firestore.dart";
import "package:flutter/material.dart";
import "package:things/feature/auth/logged_user_provider.dart";
import "package:things/feature/group/group_creation_editor.dart";
import "package:things/feature/group/group_preview.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/feature/group/model/group_fs.dart";

@RoutePage()
class GroupSelectorScreen extends StatefulWidget {
  const GroupSelectorScreen({Key? key}) : super(key: key);

  @override
  State<GroupSelectorScreen> createState() => _GroupSelectorScreenState();
}

class _GroupSelectorScreenState extends State<GroupSelectorScreen> {
  @override
  Widget build(BuildContext context) {
    return ScaffoldCustom(
      pageTitle: localizedText(context).groupSelection,
      appBar: AppBar(title: Text(localizedText(context).selectA(localizedText(context).group(1).toLowerCase()))),
      floatingActionButton: (!getProvider<LoggedUserProvider>(context, listen: true).userIsLogged || getProvider<LoggedUserProvider>(context, listen: true).user.selectedGroup.isNullOrEmpty)
          ? const SizedBox.shrink()
          : FloatingActionButton.extended(
              onPressed: () => GroupCreationEditor.openInDialog(context),
              label: Text(localizedText(context).newSomething(localizedText(context).group(1))),
              icon: const Icon(Icons.add_rounded),
            ),
      body: StreamBuilder<QuerySnapshot<GroupFS>>(
        stream: GroupFS.groupsOfUserStream(),
        builder: (BuildContext context, AsyncSnapshot<QuerySnapshot<GroupFS>> groupsSnapshot) {
          if (groupsSnapshot.hasError) {
            return Text('${localizedText(context).somethingWentWrongWith("groups stream: ")} ${groupsSnapshot.error}');
          }

          if (groupsSnapshot.connectionState == ConnectionState.waiting && !groupsSnapshot.hasData) {
            // return Text(localizedText(context).loading(localizedText(context).group(2)));
            return ShimmerEffect(
              enabled: true,
              child: Column(
                children: List.generate(3, (index) => const CustomCard(child: SizedBox(height: 120, width: double.infinity))),
              ),
            );
          }
          List<GroupFS> groupsFS = [];
          if (groupsSnapshot.data?.docs.isNotEmpty ?? false) {
            groupsFS = groupsSnapshot.data!.docs.map((DocumentSnapshot document) => document.data()! as GroupFS).toList();
          }

          return Column(
            children: [
              const Gap.vertical(),
              ...groupsFS.map((GroupFS group) {
                return GroupPreview(group: group);
              }),
              const Gap.vertical(),
              Align(
                child: FilledButton.tonal(
                  onPressed: () => GroupCreationEditor.openInDialog(context),
                  child: Text(localizedText(context).createNew(localizedText(context).group(1).toLowerCase())),
                ),
              ),
              const Gap.vertical(),
            ].toList(),
          );
        },
      ),
    );
  }
}
