import "package:flutter/material.dart";
import "package:things/data/firestore_document.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/module/group/data/group_fs.dart";
import "package:things/module/group/data/group_repository.dart";
import "package:things/module/search/section/model/search_filter.dart";
import "package:things/module/thing/data/thing_fs.dart";
import "package:things/module/thing/data/thing_reference.dart";
import "package:things/module/thing/data/thing_repository.dart";

enum SortingMethod { updateDate, prioritization }

class ThingsSearchController {
  /// UpdatesNotifier is a notifier that every time it triggers an event, the search might become obsolete
  ThingsSearchController({required List<String> preselectedFilters}) {
    _preselectedFilters = preselectedFilters;
    _initializeFilters();
    _setupGroupListeners();
    _setupThingListeners();

    // Trigger the first search
    _updateFiltersMatches(forceCacheInvalidation: true).then((value) => _updateDisplayedThings());
  }

  String? _searchText;
  late final List<String> _preselectedFilters;
  final ValueNotifier<SortingMethod> sortingMethod = ValueNotifier(SortingMethod.updateDate);
  final ValueNotifier<Set<ValueNotifier<GroupFS?>>> _groups = GroupRepository().getAllLoaded;

  // Store listeners for disposal
  VoidCallback? _groupsListener;
  VoidCallback? _thingsUnsubscribeFunction;

  /// The filters used by the search controller.
  late final ValueNotifier<Set<ValueNotifier<SearchFilter>>> filters = ValueNotifier(
    SearchFilter.defaultFilters().map((e) => ValueNotifier<SearchFilter>(e)).toSet(),
  );

  final ValueNotifier<List<ValueNotifier<ThingFS?>>> displayedThings = ValueNotifier<List<ValueNotifier<ThingFS?>>>([]);

  void _initializeFilters() {
    // Create filters for each group
    final groupsFilters = _groups.value.map((groupNotifier) {
      return ValueNotifier<SearchFilter>(
        SearchFilter(
          id: groupNotifier.value.idSafe,
          nameBuildFunction: (context) => ValueListenableBuilder(
            valueListenable: groupNotifier,
            builder: (context, GroupFS? group, _) => Text(group?.nameFormatted ?? localizedText(context).loading(localizedText(context).group(1))),
          ),
          filterSection: FilterSection.group,
        ),
      );
    }).toSet();

    // Add the group filters to the filters' list
    filters.value = {...groupsFilters, ...filters.value};

    // Set the preselected filters as enabled
    for (var filter in filters.value) {
      filter.value = filter.value.copyWith(enabled: _preselectedFilters.contains(filter.value.id));
    }
  }

  void _setupGroupListeners() {
    _groupsListener = () {
      final groupsFilters = _groups.value.map((groupNotifier) {
        final String groupId = groupNotifier.value.idSafe;
        final SearchFilter? existingFilter = filters.value.firstWhereOrNull((element) => element.value.id == groupId)?.value;

        return ValueNotifier<SearchFilter>(
          SearchFilter(
            id: groupId,
            nameBuildFunction: (context) => ValueListenableBuilder(
              valueListenable: groupNotifier,
              builder: (context, GroupFS? group, _) => Text(group?.nameFormatted ?? localizedText(context).loading(localizedText(context).group(1))),
            ),
            filterSection: FilterSection.group,
            enabled: existingFilter?.enabled ?? _preselectedFilters.contains(groupId),
          ),
        );
      }).toSet();

      // Replace only the group filters, keep other section filters
      filters.value = {...groupsFilters, ...filters.value.where((element) => element.value.filterSection != FilterSection.group)};

      _updateFiltersMatches(forceCacheInvalidation: true).then((value) => _updateDisplayedThings());
    };

    _groups.addListener(_groupsListener!);
  }

  void _setupThingListeners() {
    // Subscribe to ThingsRepository updates notifier
    _thingsUnsubscribeFunction = ThingRepository().addUpdateListener((_, _, _, _) {
      _updateFiltersMatches(forceCacheInvalidation: true).then((value) => _updateDisplayedThings());
    });
  }

  /// Dispose of listeners to prevent memory leaks
  void dispose() {
    if (_groupsListener != null) {
      _groups.removeListener(_groupsListener!);
      _groupsListener = null;
    }

    if (_thingsUnsubscribeFunction != null) {
      _thingsUnsubscribeFunction!();
      _thingsUnsubscribeFunction = null;
    }
  }

  void toggleFilter(SearchFilter filterToToggle) {
    ValueNotifier<SearchFilter> filterNotifier = filters.value.firstWhere((element) => element.value.id == filterToToggle.id);
    filterNotifier.value = filterNotifier.value.copyWith(enabled: !filterNotifier.value.enabled);
    _updateDisplayedThings();
  }

  void updateSearchText(String? text) {
    if (text != _searchText) {
      _searchText = text;
      _updateDisplayedThings();
    }
  }

  void updateSortingMethod(SortingMethod method) {
    if (sortingMethod.value != method) {
      sortingMethod.value = method;
      _updateDisplayedThings();
    }
  }

  Future<void> _updateFiltersMatches({bool forceCacheInvalidation = false}) async {
    Set<SearchFilter> filtersValue = filters.value.map((e) => e.value).toSet();

    // Get all the filters that have been invalidated
    Set<SearchFilter> updatedFilters = await SearchFilter.getAllFiltersWithUpdatedInvalidatedMatches(
      filters: filtersValue.map((filter) {
        return forceCacheInvalidation ? filter.copyWith(invalidCachedMatches: true) : filter;
      }).toSet(),
    );

    for (SearchFilter updatedFilter in updatedFilters) {
      filters.value.firstWhere((element) => element.value.id == updatedFilter.id).value = updatedFilter;
    }
  }

  /// With the filters registered in the service, it recalculates the displayed things
  Future<void> _updateDisplayedThings() async {
    await _updateFiltersMatches();

    // Distinct filters with different "filterSection" use an AND operator
    // Distinct filters with the same "filterSection" use an OR operator
    Set<Set<ThingFS>> filteredPerSection = {};
    for (FilterSection section in FilterSection.values) {
      // Fore each section, get the filters that are enabled and belong to that section
      Set<SearchFilter> relatedSections = filters.value
          .map((filter) => filter.value)
          .where((element) => element.filterSection == section && element.enabled == true)
          .toSet();
      if (relatedSections.isNotEmpty) {
        Set<ThingFS> thingsWithSameSectionOf = {};
        for (SearchFilter section in relatedSections) {
          thingsWithSameSectionOf.addAll(section.matchingThings ?? {});
        }
        filteredPerSection.add(thingsWithSameSectionOf);
      }
    }

    // save only those ThingFS that are in all the sets within filteredPerSection
    Set<ThingFS> filtered = {};
    if (filteredPerSection.isNotEmpty) {
      filtered = filteredPerSection.first;
      for (Set<ThingFS> set in filteredPerSection) {
        filtered = filtered.intersection(set);
      }
    }

    // Now that the filters processed, we can finally filter by the search text
    late final List<String> results;
    if (_searchText.isNullOrEmpty) {
      // Sort by the selected sorting method
      List<ThingFS> sortedFiltered = filtered.toList();
      
      if (sortingMethod.value == SortingMethod.updateDate) {
        // Sort by updateDate descending (newest first)
        sortedFiltered.sort((a, b) {
          final aDate = a.updateDate ?? DateTime.fromMillisecondsSinceEpoch(0);
          final bDate = b.updateDate ?? DateTime.fromMillisecondsSinceEpoch(0);
          return bDate.compareTo(aDate);
        });
      } else {
        // Sort by prioritization algorithm
        sortedFiltered.sort((a, b) => a.compareForSorting(b));
      }
      
      results = sortedFiltered.map((e) => e.id!).toList();
    } else {
      // Perform a fuzzy search on the filtered things, getting the things sorted by similarity
      List<ThingRef> searchResults = ThingRepository().thingsSearch(searchText: _searchText!, things: filtered, limit: 50);
      results = searchResults.map((e) => e.thingId).toList();
    }

    displayedThings.value = ThingRepository().get(results);

    // Update the displayed number of each filter
    for (ValueNotifier<SearchFilter> filterNotifier in filters.value) {
      SearchFilter filter = filterNotifier.value;
      filterNotifier.value = filter.copyWith(displayedNumber: filter.getDisplayedNumber(outOf: displayedThings.value.map((e) => e.value).toSet()));
    }

    Debug.log("Displayed things updated: ${displayedThings.value.length}", signature: "🔍 ");
  }

  /// Returns the filters grouped by section, a map with the filterSection as the key and the list of filter IDs as the value
  Map<FilterSection, List<String>> getFiltersBySection() {
    Set<SearchFilter> filtersValues = filters.value.map((e) => e.value).toSet();
    filtersValues.removeWhere((element) => element.id == null);
    Map<FilterSection, List<SearchFilter>> splitFilters = {};
    for (var filter in filtersValues) {
      if (splitFilters.containsKey(filter.filterSection)) {
        splitFilters[filter.filterSection]!.add(filter);
      } else {
        splitFilters[filter.filterSection] = [filter];
      }
    }
    return splitFilters.map((key, value) => MapEntry(key, value.map((e) => e.id!).toList()));
  }

  ValueNotifier<SearchFilter> getFilterListenable({required String filterId}) {
    return filters.value.firstWhere((element) => element.value.id == filterId);
  }
}
