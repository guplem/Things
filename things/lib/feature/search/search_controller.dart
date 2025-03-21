import "package:flutter/material.dart";
import "package:things/feature/group/data/group_fs.dart";
import "package:things/feature/group/data/group_repository.dart";
import "package:things/feature/search/section/model/search_filter.dart";
import "package:things/feature/thing/data/thing_fs.dart";
import "package:things/feature/thing/data/thing_reference.dart";
import "package:things/feature/thing/data/thing_repository.dart";
import "package:things/flutter_essentials/library.dart";

class ThingsSearchController {
  /// UpdatesNotifier is a notifier that every time it triggers an event, the search might become obsolete
  ThingsSearchController(ValueNotifier updatesNotifier, {required List<String> preselectedFilters}) {
    // Create a filter for each group currently loaded
    final ValueNotifier<Set<ValueNotifier<GroupFS>>> groups = GroupRepository().getAllLoaded;
    final groupsFilters = groups.value.map((groupNotifier) {
      // Create the filter for the loaded group
      return ValueNotifier<SearchFilter>(SearchFilter(
        id: groupNotifier.value.id ?? groupNotifier.value.creationId,
        nameBuildFunction: (context) => ValueListenableBuilder(valueListenable: groupNotifier, builder: (context, GroupFS group, _) => Text(group.nameFormatted)),
        filterSection: FilterSection.group,
        enabled: preselectedFilters.contains(groupNotifier.value.id ?? groupNotifier.value.creationId),
      ));
    });
    // Add the group filters to the filters' list
    filters.value = {...groupsFilters, ...filters.value};

    // Trigger the first search now that the filters are configured
    updateFiltersMatches(forceCacheInvalidation: true).then((value) => _updateDisplayedThings());

    // Add a listener to the full list of groups so if a new group is added or removed, the filters' list is updated to match
    groups.addListener(() {
      // Re-create the filters for the groups
      final groupsFilters = groups.value.map((groupNotifier) {
        final SearchFilter? existingFilter = filters.value.firstWhereOrNull((element) => element.value.id == (groupNotifier.value.id ?? groupNotifier.value.creationId))?.value;

        // Create the filter for the loaded group
        return ValueNotifier<SearchFilter>(SearchFilter(
          id: groupNotifier.value.id ?? groupNotifier.value.creationId,
          nameBuildFunction: (context) => ValueListenableBuilder(valueListenable: groupNotifier, builder: (context, GroupFS group, _) => Text(group.nameFormatted)),
          filterSection: FilterSection.group,
          // If the group is new, it is enabled if it is in the "preselected filters". Otherwise, leave the previous state
          enabled: existingFilter?.enabled ?? preselectedFilters.contains(groupNotifier.value.id ?? groupNotifier.value.creationId),
        ));
      });
      // Add the group filters to the filters' list, replacing the previous ones
      filters.value = {...groupsFilters, ...filters.value.where((element) => element.value.filterSection != FilterSection.group)};
      // Trigger a new search now that the filters are updated
      updateFiltersMatches(forceCacheInvalidation: true).then((value) => _updateDisplayedThings());
    });

    // Trigger a new search when the list of things changes
    updatesNotifier.addListener(() {
      updateFiltersMatches(forceCacheInvalidation: true).then((value) => _updateDisplayedThings());
    });

    //Note: The list of things is not necessary to be saved since it will eb re-obtained from the repository whenever it is needed
  }

  String? _searchText;

  /// The filters used by the search controller.
  /// Initially, it is set to the default filters, but they will be immediately overwritten by the constructor
  late final ValueNotifier<Set<ValueNotifier<SearchFilter>>> filters = ValueNotifier(SearchFilter.defaultFilters().map((e) => ValueNotifier<SearchFilter>(e)).toSet());

  final ValueNotifier<List<ValueNotifier<ThingFS>>> displayedThings = ValueNotifier<List<ValueNotifier<ThingFS>>>([]);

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

  Future<void> updateFiltersMatches({bool forceCacheInvalidation = false}) async {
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
    await updateFiltersMatches();

    // Distinct filters with different "filterSection" use an AND operator
    // Distinct filters with the same "filterSection" use an OR operator
    Set<Set<ThingFS>> filteredPerSection = {};
    for (FilterSection section in FilterSection.values) {
      // Fore each section, get the filters that are enabled and belong to that section
      Set<SearchFilter> relatedSections = filters.value.map((filter) => filter.value).where((element) => element.filterSection == section && element.enabled == true).toSet();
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
