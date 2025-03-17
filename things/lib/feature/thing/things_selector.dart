import "dart:async";
import "package:flutter/material.dart";
import "package:things/global/widgets/data_widget.dart";
import "package:things/feature/thing/data/thing_fs.dart";
import "package:things/feature/thing/data/thing_reference.dart";
import "package:things/feature/thing/data/thing_repository.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";

class ThingsSelector extends DataWidget<Set<ThingRef>?, Set<ThingRef>> {
  final Set<String> thingIdsToExcludeFromResults;

  const ThingsSelector({
    super.key,
    super.initialValue,
    required super.onUpdate,
    this.thingIdsToExcludeFromResults = const {},
  });

  @override
  State<ThingsSelector> createState() => _ThingsSelectorState();
}

class _ThingsSelectorState extends State<ThingsSelector> {
  final TextEditingController searchTextController = TextEditingController();
  Set<ValueNotifier<ThingFS?>> selected = {};
  Set<ValueNotifier<ThingFS?>> filteredOptions = {};
  String searchQuery = "";
  Timer? _debounce;
  final ValueNotifier<bool> _isFiltering = ValueNotifier<bool>(false);

  @override
  void initState() {
    super.initState();
    if (widget.initialValue != null) {
      List<ValueNotifier<ThingFS?>> selectedNotifiers = ThingRepository().get(widget.initialValue!.map((e) => e.thingId).toList());
      selected.addAll(selectedNotifiers.toSet());
    }
    _updateFilteredOptions();
  }

  @override
  void didUpdateWidget(ThingsSelector oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.thingIdsToExcludeFromResults != widget.thingIdsToExcludeFromResults) {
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

    // Schedule filtering work off the UI thread
    Future.microtask(() async {
      List<ThingRef> searchResults = ThingRepository().thingsSearch(searchText: searchQuery, things: ThingRepository().thingsNotDeletedRawData);
      // Exclude already selected things
      searchResults.removeWhere((element) => selected.any((selectedThing) => selectedThing.value?.id == element.thingId));
      // Exclude things to exclude
      final filteredSearchResults = searchResults.where((element) => !widget.thingIdsToExcludeFromResults.contains(element.thingId)).toSet();
      // Get the value notifiers for the filtered search results
      final List<ValueNotifier<ThingFS?>> dataSet = ThingRepository().get(filteredSearchResults.map((e) => e.thingId).toList());

      if (mounted) {
        setState(() {
          filteredOptions = dataSet.toSet();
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
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: Padding(
                    padding: const EdgeInsets.all(10),
                    child: SizedBox.square(dimension: 10, child: isFiltering ? const CircularProgressIndicator() : null),
                  ),
                  hintText: localizedText(context).selectAFem(localizedText(context).thing(1)),
                ),
                onChanged: _onSearchChanged,
                onEditingComplete: () => FocusManager.instance.primaryFocus?.unfocus(),
              );
            },
          ),
          const Gap.verticalNewSection(),
          Builder(
            builder: (context) {
              List<Widget> listItems = [
                ...selected,
                ...filteredOptions.where((element) => !selected.contains(element)),
              ].map(
                (ValueNotifier<ThingFS?> thingNotifier) {
                  return CheckboxListTileItem(
                    thingNotifier: thingNotifier,
                    isSelected: selected.contains(thingNotifier),
                    onSelectionChanged: (isSelected) {
                      setState(() {
                        if (isSelected) {
                          selected.add(thingNotifier);
                        } else {
                          selected.remove(thingNotifier);
                          // Refresh filtered options, maybe the search matches the unselected
                          _updateFilteredOptions();
                        }
                        widget.onUpdate(selected.map((e) => e.value!.asRef()).toSet());
                      });
                    },
                  );
                },
              ).toList();

              return Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      ...listItems,
                      if (searchQuery.isNotEmpty && filteredOptions.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16.0),
                          child: Text(localizedText(context).noResultsFound),
                        ),
                    ],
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

// Extract checkbox item to avoid rebuilding the entire list when just one selection changes
class CheckboxListTileItem extends StatelessWidget {
  final ValueNotifier<ThingFS?> thingNotifier;
  final bool isSelected;
  final ValueChanged<bool> onSelectionChanged;

  const CheckboxListTileItem({
    super.key,
    required this.thingNotifier,
    required this.isSelected,
    required this.onSelectionChanged,
  });

  @override
  Widget build(BuildContext context) {
    try {
      return ValueListenableBuilder(
          valueListenable: thingNotifier,
          builder: (context, ThingFS? thing, _) {
            return CheckboxListTile(
              value: isSelected,
              selected: isSelected,
              title: thing != null ? Text(thing.nameFormatted) : Text(localizedText(context).loading(localizedText(context).thing(1))),
              onChanged: (state) => onSelectionChanged(state ?? false),
            );
          });
    } catch (e) {
      // Thing might have been removed or not found
      return const SizedBox.shrink();
    }
  }
}
