import "package:auto_route/auto_route.dart";
import "package:cloud_firestore/cloud_firestore.dart";
import "package:flutter/material.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/feature/group/groups_selected_editor.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/feature/thing/thing_preview.dart";
import "package:things/feature/auth/logged_user_provider.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/theme/theme.dart";

@RoutePage()
class TrashScreen extends StatefulWidget {
  final String? selectedGroupId;

  const TrashScreen({Key? key, this.selectedGroupId}) : super(key: key);

  @override
  State<TrashScreen> createState() => _TrashScreenState();
}

class _TrashScreenState extends State<TrashScreen> {
  String? selectedGroupId;

  @override
  void initState() {
    super.initState();
    selectedGroupId = widget.selectedGroupId;
  }

  @override
  Widget build(BuildContext context) {
    return ScaffoldCustom(
      pageTitle: localizedText(context).trash,
      appBar: AppBar(title: Text(localizedText(context).trash)),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AreaCard(child: Text(localizedText(context).reminderToRecreateDependenciesAndRequirements)),
          const Gap.verticalNewSection(),
          GroupSelectedEditor(onUpdate: (String newId) => setState(() => selectedGroupId = newId), initialValue: selectedGroupId),
          const SizedBox(height: ThemeCustom.spaceVertical / 2),
          if (selectedGroupId != null)
            StreamBuilder<QuerySnapshot<ThingFS>>(
              stream: ThingFS.thingsInGroupStream(groupId: selectedGroupId!),
              builder: (context, thingsSnapshot) {
                if (thingsSnapshot.hasError) {
                  return Center(child: Text(localizedText(context).somethingWentWrongWith("things in group stream: ${thingsSnapshot.error}")));
                }

                if (thingsSnapshot.connectionState == ConnectionState.waiting && !thingsSnapshot.hasData) {
                  return Center(child: Text(localizedText(context).loading(localizedText(context).thing(2))));
                }

                List<ThingFS> thingsFS = [];
                if (thingsSnapshot.data?.docs.isNotEmpty ?? false) {
                  thingsFS = thingsSnapshot.data?.docs.map((DocumentSnapshot document) => document.data()! as ThingFS).toList() ?? [];
                  thingsFS.removeWhere((ThingFS thing) => thing.deletionDate == null);
                  thingsFS.sort((b, a) => (a.deletionDate ?? DateTime.now()).compareTo(b.deletionDate ?? DateTime.now()));
                }

                return Column(
                  children: [
                    if (thingsFS.isNotEmpty) ...thingsFS.map((ThingFS thing) => ThingPreview(thing: thing)).toList(),
                  ],
                );
              },
            ),
        ],
      ),
    );
  }
}
