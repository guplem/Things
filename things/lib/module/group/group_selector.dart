import "dart:async";

import "package:flutter/material.dart";
import "package:things/data/firestore_document.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/global/widgets/data_widget.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/module/group/data/group_fs.dart";
import "package:things/module/group/data/group_repository.dart";
import "package:things/theme/app_icons.dart";

class GroupSelector extends DataWidget<String?, GroupFS> {
  final Set<String> excludeFromResults;

  const GroupSelector({super.key, super.initialValue, required super.onUpdate, this.excludeFromResults = const {}});

  @override
  State<GroupSelector> createState() => _GroupSelectorState();
}

class _GroupSelectorState extends State<GroupSelector> {
  final TextEditingController searchTextController = TextEditingController();
  String? selected;
  String searchQuery = "";
  Timer? _debounce;
  List<ValueNotifier<GroupFS?>> filteredOptions = [];
  final ValueNotifier<bool> _isFiltering = ValueNotifier<bool>(false);

  @override
  void initState() {
    super.initState();
    selected = widget.initialValue;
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
    _isFiltering.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    // Debounce the search query to avoid making too many searches
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 200), () {
      if (searchQuery != query) {
        searchQuery = query;
        _updateFilteredOptions();
      }
    });
  }

  void _updateFilteredOptions() {
    _isFiltering.value = true;

    // Schedule this work to happen after the current frame
    // to avoid blocking the UI thread
    Future.microtask(() {
      final Set<ValueNotifier<GroupFS?>> options = GroupRepository().getAllLoaded.value;
      final List<ValueNotifier<GroupFS?>> searchresults = options
          .where((option) {
            return option.value != null;
          })
          .where((option) {
            // Exclude things to exclude
            return !widget.excludeFromResults.contains(option.value!.id);
          })
          .where((option) {
            // Filter by search query
            return searchQuery.isNullOrEmpty || (option.value!.name ?? "").toLowerCase().contains(searchQuery.toLowerCase());
          })
          .toList();

      if (mounted) {
        setState(() {
          filteredOptions = searchresults;
          _isFiltering.value = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: kThemeAnimationDuration,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          ValueListenableBuilder<bool>(
            valueListenable: _isFiltering,
            builder: (context, isFiltering, child) {
              return TextField(
                controller: searchTextController,
                decoration: InputDecoration(
                  hintText: localizedText(context).searchSomething(localizedText(context).group(2)),
                  prefixIcon: const Icon(AppIcons.search),
                  suffixIcon: Padding(
                    padding: const EdgeInsets.all(10),
                    child: SizedBox.square(dimension: 10, child: isFiltering ? const CircularProgressIndicator() : null),
                  ),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0)),
                ),
                onEditingComplete: () => FocusManager.instance.primaryFocus?.unfocus(),
                onChanged: _onSearchChanged,
              );
            },
          ),
          const Gap.verticalNewSection(),
          // Use a ValueListenableBuilder to avoid unnecessary rebuilds
          Builder(
            builder: (context) {
              List<Widget> listItems = filteredOptions.map((groupNotifier) {
                return ValueListenableBuilder(
                  valueListenable: groupNotifier,
                  builder: (context, GroupFS? group, _) {
                    if (group == null) return const SizedBox.shrink();
                    return RadioListTile<String>(
                      title: Text(group.nameFormatted, overflow: TextOverflow.ellipsis),
                      selected: selected == group.idSafe,
                      value: group.idSafe,
                      dense: true,
                    );
                  },
                );
              }).toList();

              return Flexible(
                child: RadioGroup<String>(
                  groupValue: selected,
                  onChanged: (value) {
                    if (value == null) return;
                    final notifier = filteredOptions.firstWhere((g) => g.value?.idSafe == value, orElse: () => ValueNotifier(null));
                    if (notifier.value == null) return;
                    setState(() => selected = value);
                    widget.onUpdate(notifier.value!);
                  },
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        ...listItems,
                        if (searchQuery.isNotEmpty && filteredOptions.isEmpty)
                          Padding(padding: const EdgeInsets.symmetric(vertical: 16.0), child: Text(localizedText(context).noResultsFound)),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

// Extract item rendering to avoid rebuilding the entire list when just one selection changes
class RadioListTileItem extends StatelessWidget {
  final ValueNotifier<GroupFS?> groupNotifier;
  final bool isSelected;
  final ValueChanged<String> onSelect;

  const RadioListTileItem({super.key, required this.groupNotifier, required this.isSelected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: groupNotifier,
      builder: (context, GroupFS? group, _) {
        return RadioListTile<String>(
          title: Text(group?.nameFormatted ?? localizedText(context).loading(localizedText(context).group(2)), overflow: TextOverflow.ellipsis),
          selected: isSelected,
          value: group.idSafe,
          dense: true,
        );
      },
    );
  }
}
