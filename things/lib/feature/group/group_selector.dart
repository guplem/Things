// ignore_for_file: unnecessary_null_comparison

import "package:flutter/material.dart";
import "package:things/custom_widgets/data_widget.dart";
import "package:things/feature/group/data/group_fs.dart";
import "package:things/feature/group/data/group_repository.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/flutter_essentials/library.dart";

class GroupSelector extends DataWidget<String?, GroupFS> {
  final Set<String> excludeFromResults;

  const GroupSelector({
    super.key,
    required super.initialValue,
    required super.onUpdate,
    required this.excludeFromResults,
  });

  @override
  State<GroupSelector> createState() => _ThingsSelectorState();
}

class _ThingsSelectorState extends State<GroupSelector> {
  final TextEditingController searchTextController = TextEditingController();
  String? selected;

  @override
  void initState() {
    super.initState();
    selected = widget.initialValue;
  }

  @override
  void dispose() {
    searchTextController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Set<ValueNotifier<GroupFS>>>(
      valueListenable: GroupRepository().dataNotifiers,
      builder: (BuildContext context, options, child) {
        var filteredOptions = options.where((notifier) => !widget.excludeFromResults.contains(notifier.value.id)).where((notifier) => searchTextController.text.isNullOrEmpty || (notifier.value.name ?? "").toLowerCase().contains(searchTextController.text.toLowerCase())).toList();

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Gap.verticalNewSection(),
            // Search field at the top
            TextField(
              controller: searchTextController,
              decoration: InputDecoration(
                hintText: localizedText(context).searchSomething(localizedText(context).group(2)),
              ),
              onEditingComplete: () => FocusManager.instance.primaryFocus?.unfocus(),
              onChanged: (text) => setState(() {}), // To update the displayed options
            ),
            const Gap.vertical(),
            // Scrollable list for the groups
            Flexible(
              child: filteredOptions.isEmpty
                  ? ShimmerEffect.lines(enabled: options.isEmpty, lines: 3)
                  : ListView.builder(
                      shrinkWrap: true,
                      itemCount: filteredOptions.length,
                      itemBuilder: (context, index) {
                        final notifier = filteredOptions[index];
                        final group = notifier.value;
                        return RadioListTile<String>(
                          title: Text(group.nameFormatted),
                          selected: selected == group.id,
                          value: group.id ?? group.creationId,
                          groupValue: selected,
                          onChanged: (value) => setState(() {
                            selected = value;
                            widget.onUpdate(group);
                          }),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}
