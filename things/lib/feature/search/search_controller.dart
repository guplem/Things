import "package:flutter/material.dart";
import "package:things/feature/search/section/model/search_filter.dart";
import "package:things/feature/thing/data/thing_fs.dart";
import "package:things/feature/thing/data/thing_reference.dart";
import "package:things/feature/thing/data/thing_repository.dart";
import "package:things/flutter_essentials/library.dart";

class ThingsSearchController {
  ThingsSearchController(ValueNotifier updatesNotifier) {
    updateFiltersMatches(forceCacheInvalidation: true).then((value) => _updateDisplayedThings());
    // Trigger a new search when the list of things changes
    updatesNotifier.addListener(() {
      updateFiltersMatches(forceCacheInvalidation: true).then((value) => _updateDisplayedThings());
    });
    // The list of things is not necessary to be saved since it will eb re-obtained from the repository whenever it is needed
  }

  String? _searchText;

  late final Set<ValueNotifier<SearchFilter>> _filters = SearchFilter.defaultFilters().map((e) => ValueNotifier<SearchFilter>(e)).toSet();

  final ValueNotifier<List<ValueNotifier<ThingFS>>> displayedThings = ValueNotifier<List<ValueNotifier<ThingFS>>>([]);

  void toggleFilter(SearchFilter filterToToggle) {
    ValueNotifier<SearchFilter> filterNotifier = _filters.firstWhere((element) => element.value.id == filterToToggle.id);
    filterNotifier.value = filterNotifier.value.copyWith(enabled: !filterNotifier.value.enabled);
    _updateDisplayedThings();
  }

  void updateSearchText(String? text) {
    if (text != _searchText) {
      _searchText = text;
      _updateDisplayedThings();
    }
  }

  Future<void> updateFiltersMatches({bool forceCacheInvalidation = false}) async {
    Set<SearchFilter> filters = _filters.map((e) => e.value).toSet();

    // Get all the filters that have been invalidated
    Set<SearchFilter> updatedFilters = await SearchFilter.getAllFiltersWithUpdatedInvalidatedMatches(
      filters: filters.map((filter) {
        return forceCacheInvalidation ? filter.copyWith(invalidCachedMatches: true) : filter;
      }).toSet(),
    );

    for (SearchFilter updatedFilter in updatedFilters) {
      _filters.firstWhere((element) => element.value.id == updatedFilter.id).value = updatedFilter;
    }
  }

  /// With the filters registered in the service, it recalculates the displayed things
  Future<void> _updateDisplayedThings() async {
    await updateFiltersMatches();

    // Distinct filters with different "filterSection" use an AND operator
    // Distinct filters with the same "filterSection" use an OR operator
    Set<Set<ThingFS>> filteredPerSection = {};
    for (FilterSection section in FilterSection.values) {
      // Fore each section, get the filters that are enabled and belong to that section
      Set<SearchFilter> relatedSections = _filters.map((filter) => filter.value).where((element) => element.filterSection == section && element.enabled == true).toSet();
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
      results = filtered.map((e) => e.id!).toList();
    } else {
      List<ThingRef> searchResults = ThingRepository().thingsSearch(searchText: _searchText!, things: filtered, limit: 50);
      results = searchResults.map((e) => e.thingId).toList();
    }

    displayedThings.value = ThingRepository().get(results).where((notifier) => notifier.value != null).map((notifier) => notifier as ValueNotifier<ThingFS>).toList();

    // Update the displayed number of each filter
    for (ValueNotifier<SearchFilter> filterNotifier in _filters) {
      SearchFilter filter = filterNotifier.value;
      filterNotifier.value = filter.copyWith(displayedNumber: filter.getDisplayedNumber(outOf: displayedThings.value.map((e) => e.value).toSet()));
    }

    Debug.log("Displayed things updated: ${displayedThings.value.length}", signature: "🔍 ");
  }

  /// Returns the filters grouped by section, a list of the distinct sections with the filters of each section
  List<List<String>> getFiltersBySection() {
    Set<SearchFilter> filters = _filters.map((e) => e.value).toSet();
    filters.removeWhere((element) => element.id == null);
    List<List<SearchFilter>> splitFilters = [];
    for (var filter in filters) {
      if (splitFilters.any((element) => element.first.filterSection == filter.filterSection)) {
        splitFilters.firstWhere((element) => element.first.filterSection == filter.filterSection).add(filter);
      } else {
        splitFilters.add([filter]);
      }
    }
    for (var element in splitFilters) {
      element.sort((SearchFilter a, SearchFilter b) => a.sortIndex - b.sortIndex);
    }
    splitFilters.sort((List<SearchFilter> a, List<SearchFilter> b) => a.first.sortIndex - b.first.sortIndex);
    return splitFilters.map((e) => e.map((e) => e.id!).toList()).toList();
  }

  ValueNotifier<SearchFilter> getFilterListenable({required String filterId}) {
    return _filters.firstWhere((element) => element.value.id == filterId);
  }
}
