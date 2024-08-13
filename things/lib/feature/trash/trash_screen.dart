import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "package:things/feature/thing/data/thing_repository.dart";
import "package:things/feature/thing/thing_trash_preview.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/feature/group/group_selected_editor.dart";
import "package:things/feature/thing/data/thing_fs.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/theme/theme_custom.dart";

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
    return ScaffoldCustom.scrollable(
        pageTitle: localizedText(context).trash,
        appBar: AppBar(title: Text(localizedText(context).trash)),
        bodyBuilder: (BuildContext context, ScrollController scrollController) {
          return SingleChildScrollView(
            controller: scrollController,
            child: SmartPaddingCenterColumn(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AreaCard(child: Text(localizedText(context).reminderToRecreateDependenciesAndRequirements)),
                  const Gap.verticalNewSection(),
                  GroupSelectedEditor(onUpdate: (String newId) => setState(() => selectedGroupId = newId), initialValue: selectedGroupId),
                  const SizedBox(height: ThemeCustom.spaceVertical / 2),
                  if (selectedGroupId != null)
                    StreamBuilder<Set<ThingFS>>(
                      stream: ThingRepository().fetchAll(previousDocumentIds: [selectedGroupId!]).stream(),
                      builder: (context, thingsSnapshot) {
                        if (thingsSnapshot.hasError) {
                          return Center(child: Text(localizedText(context).somethingWentWrongWith("things in group stream: ${thingsSnapshot.error}")));
                        }

                        if (thingsSnapshot.connectionState == ConnectionState.waiting && !thingsSnapshot.hasData) {
                          return Center(child: Text(localizedText(context).loading(localizedText(context).thing(2))));
                        }

                        List<ThingFS> thingsFS = [];
                        if (thingsSnapshot.data?.isNotEmpty ?? false) {
                          thingsFS = thingsSnapshot.data?.toList() ?? [];
                          thingsFS.removeWhere((ThingFS thing) => thing.deletionDate == null);
                          thingsFS.sort((b, a) => (a.deletionDate ?? DateTime.now()).compareTo(b.deletionDate ?? DateTime.now()));
                        }

                        return Column(
                          children: [
                            if (thingsFS.isNotEmpty) ...thingsFS.map((ThingFS thing) => ThingTrashPreview(thing: thing)).toList(),
                          ],
                        );
                      },
                    ),
                ],
              ),
            ),
          );
        });
  }
}
