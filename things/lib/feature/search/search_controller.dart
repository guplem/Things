import "package:flutter/material.dart";
import "package:things/feature/search/section/model/search_filter.dart";
import "package:things/feature/thing/data/thing_fs.dart";
import "package:things/feature/thing/data/thing_reference.dart";
import "package:things/feature/thing/data/thing_repository.dart";
import "package:things/flutter_essentials/library.dart";

class ThingsSearchController {
  ThingsSearchController(ValueNotifier updatesNotifier) {
    // Trigger a new search when the list of things changes
    updatesNotifier.addListener(() => _updateDisplayedThings());
    // The list of things is not necessary to be saved since it will eb re-obtained from the repository whenever it is needed
  }

  String? _searchText;

  late final Set<ValueNotifier<SearchFilter>> _filters = SearchFilter.defaultFilters().map((e) => ValueNotifier<SearchFilter>(e)).toSet();

  final ValueNotifier<List<ValueNotifier<ThingFS>>> displayedThings = ValueNotifier<List<ValueNotifier<ThingFS>>>([]);

  void _updateFilterData({required SearchFilter updated, required bool recalculateMatchesAndUpdateDisplayedThings}) {
    ValueNotifier<SearchFilter> filterNotifier = _filters.firstWhere((element) => element.value.id == updated.id);
    // The cache is invalidated so the matches are recalculated
    filterNotifier.value = filterNotifier.value.copyWith(invalidCachedMatches: recalculateMatchesAndUpdateDisplayedThings);
    if (recalculateMatchesAndUpdateDisplayedThings) _updateDisplayedThings();
  }

  void toggleFilter(SearchFilter filter) {
    _updateFilterData(updated: filter.copyWith(enabled: !filter.enabled), recalculateMatchesAndUpdateDisplayedThings: true);
  }

  void updateSearchText(String? text) {
    if (text != _searchText) {
      _searchText = text;
      _updateDisplayedThings();
    }
  }

  /// With the filters registered in the service, it recalculates the displayed things
  Future<void> _updateDisplayedThings() async {
    Debug.log("Updating displayed things", signature: "🔍 ");

    Set<SearchFilter> filtersWithUpdatedMatches = await SearchFilter.getAllFiltersWithUpdatedInvalidatedMatches(sections: _filters.map((e) => e.value).toSet());

    // Filters with different "filterSection" use an AND operator with filters with other "filterSection"
    // Filters with the same "filterSection" use an OR operator with filters with the same "filterSection"
    Set<Set<ThingFS>> filteredPerSection = {};
    for (FilterSection section in FilterSection.values) {
      Set<SearchFilter> relatedSections = filtersWithUpdatedMatches.where((element) => element.filterSection == section && element.enabled == true).toSet();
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

    for (SearchFilter filter in filtersWithUpdatedMatches) {
      _updateFilterData(
        updated: filter.copyWith(displayedNumber: filter.getDisplayedNumber(outOf: filtered)),
        recalculateMatchesAndUpdateDisplayedThings: false, // False because it just recalculated the matches
      );
    }

    late final List<String> displayedThings;
    // Now that the sections have been updated, we can filter by the search text
    if (_searchText.isNullOrEmpty) {
      displayedThings = filtered.map((e) => e.id!).toList();
    } else {
      List<ThingRef> suggestionsRef = ThingRepository().thingsSearch(searchText: _searchText!, things: filtered, limit: 50);
      displayedThings = suggestionsRef.map((e) => e.thingId).toList();
    }

    this.displayedThings.value = ThingRepository().get(displayedThings).where((thing) => thing.value != null).toList() as List<ValueNotifier<ThingFS>>;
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
