import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "package:things/feature/group/data/group_fs.dart";
import "package:things/feature/group/data/group_repository.dart";
import "package:things/feature/thing/thing_creation.dart";
import "package:things/feature/thing/things_of_group_list.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";

@RoutePage()
class ThingsOfGroupScreen extends StatefulWidget {
  const ThingsOfGroupScreen({Key? key, @PathParam("groupId") required this.groupId, this.group}) : super(key: key);

  final String groupId;
  final GroupFS? group;

  @override
  State<ThingsOfGroupScreen> createState() => _ThingsOfGroupScreenState();
}

class _ThingsOfGroupScreenState extends State<ThingsOfGroupScreen> {
  GroupFS? group;

  @override
  void initState() {
    super.initState();
    FlutterShortcuts.ensureResourceLoaded<GroupFS>(
      resourceOriginal: widget.group,
      loadFunction: () => GroupRepository().fetchSingle([widget.groupId]).future<GroupFS>(),
      onceLoaded: (GroupFS? groupLoaded) {
        setState(() {
          group = groupLoaded!;
          Debug.logSuccessDownload("Group loaded: ${group?.id}");
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return ScaffoldCustom.scrollable(
      pageTitle: "${group?.nameFormatted ?? ""} - ${localizedText(context).group(1)}",
      appBar: AppBar(
        title: Text(localizedText(context).thing(2)),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => ThingCreation.openInDialog(context, groupOfThing: widget.groupId),
        label: Text(localizedText(context).newFem(localizedText(context).thing(1))),
        icon: const Icon(Icons.add_rounded),
      ),
      bodyBuilder: (BuildContext context, ScrollController scrollController) {
        return ThingsOfGroupList(groupId: widget.groupId, group: group, scrollController: scrollController);
      },
    );
  }
}
