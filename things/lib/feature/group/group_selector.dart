import "package:flutter/material.dart";
import "package:things/custom_widgets/data_widget.dart";
import "package:things/feature/group/data/group_fs.dart";
import "package:things/feature/group/data/group_repository.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/flutter_essentials/library.dart";
import "dart:async";

import "package:things/theme/theme_custom.dart";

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
  String searchQuery = "";
  Timer? _debounce;
  List<ValueNotifier<GroupFS>> _filteredOptions = [];

  @override
  void initState() {
    super.initState();
    selected = widget.initialValue;
    // Initial filtering without search
    _updateFilteredOptions();
  }

  @override
  void didUpdateWidget(GroupSelector oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.excludeFromResults != widget.excludeFromResults) {
      _updateFilteredOptions();
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    searchTextController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      // Only update state if the query changed
      if (searchQuery != query) {
        setState(() {
          searchQuery = query;
          _updateFilteredOptions();
        });
      }
    });
  }

  void _updateFilteredOptions() {
    final options = GroupRepository().dataNotifiers.value;
    _filteredOptions = options.where((notifier) => !widget.excludeFromResults.contains(notifier.value.id)).where((notifier) => searchQuery.isNullOrEmpty || (notifier.value.name ?? "").toLowerCase().contains(searchQuery.toLowerCase())).toList();
  }

  Widget _buildListItems() {
    if (_filteredOptions.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16.0),
          child: Text(localizedText(context).noResultsFound),
        ),
      );
    }

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: _filteredOptions.map((notifier) {
          final group = notifier.value;
          return RadioListTile<String>(
            title: Text(
              group.nameFormatted,
              overflow: TextOverflow.ellipsis,
            ),
            selected: selected == group.id,
            value: group.id ?? group.creationId,
            groupValue: selected,
            onChanged: (value) {
              setState(() {
                selected = value;
              });
              widget.onUpdate(group);
            },
            dense: true,
          );
        }).toList(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Set<ValueNotifier<GroupFS>>>(
      valueListenable: GroupRepository().dataNotifiers,
      builder: (BuildContext context, options, child) {
        // Update filtered options when options change
        if (_filteredOptions.isEmpty || options.length != _filteredOptions.length) {
          _updateFilteredOptions();
        }

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Search field at the top
            TextField(
              controller: searchTextController,
              decoration: InputDecoration(
                hintText: localizedText(context).searchSomething(localizedText(context).group(2)),
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.0),
                ),
              ),
              onEditingComplete: () => FocusManager.instance.primaryFocus?.unfocus(),
              onChanged: _onSearchChanged,
            ),
            const Gap.vertical(),
            // List items with proper constraints
            Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.5, // Dynamic height based on screen size
              ),
              decoration: BoxDecoration(
                border: Border.all(color: Theme.of(context).dividerColor),
                borderRadius: ThemeCustom.borderRadiusStandard,
              ),
              child: _buildListItems(),
            ),
          ],
        );
      },
    );
  }
}
