import "package:flutter/material.dart";
import "package:things/custom_widgets/data_widget.dart";
import "package:things/feature/group/model/group_fs.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/flutter_essentials/library.dart";

class GroupSelector extends DataWidget {
  final Set<String> excludeFromResults;

  const GroupSelector({
    Key? key,
    required String? initialValue,
    required Function(GroupFS newValue) onUpdate,
    required this.excludeFromResults,
  }) : super(
          key: key,
          onUpdate: onUpdate,
          initialValue: initialValue,
        );

  @override
  State<GroupSelector> createState() => _ThingsSelectorState();
}

class _ThingsSelectorState extends State<GroupSelector> {
  final TextEditingController searchTextController = TextEditingController();
  String? selected;
  Set<GroupFS>? options;

  @override
  void initState() {
    super.initState();

    selected = widget.initialValue;

    FlutterShortcuts.ensureResourceLoaded<List<GroupFS>>(
        resourceOriginal: null,
        loadFunction: () => GroupFS.groupsOfUserFuture(),
        onceLoaded: (List<GroupFS>? groups) {
          setState(() => options = groups?.toSet() ?? /* Placeholder */ {});
        });
  }

  @override
  void dispose() {
    searchTextController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Gap.verticalNewSection(),
        ...(options ?? {})
            .where((element) => !widget.excludeFromResults.contains(element.id))
            .where((element) => searchTextController.text.isNullOrEmpty || (element.name ?? "").toLowerCase().contains(searchTextController.text.toLowerCase()))
            .map((GroupFS group) => RadioListTile<String>(
                  title: Text(group.name ?? group.description ?? localizedText(context).noSomethingExist(localizedText(context).name)),
                  selected: selected == group.id,
                  value: group.id??group.creationId,
                  groupValue: selected,
                  onChanged: (value) => setState(() {
                    selected = value;
                    widget.onUpdate(group);
                  }),
                )),
        ShimmerEffect.lines(enabled: options == null, lines: 3),
        TextField(
          controller: searchTextController,
          decoration: InputDecoration(
            hintText: localizedText(context).searchSomething(localizedText(context).group(2)),
          ),
          onEditingComplete: () => FocusManager.instance.primaryFocus?.unfocus(),
          onChanged: (text) => setState(() {}), // To update the displayed options
        ),
      ],
    );
  }
}
