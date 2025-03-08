import "package:flutter/material.dart";
import "package:things/feature/search/section/model/search_section.dart";
import "package:things/feature/thing/data/thing_fs.dart";
import "package:things/feature/thing/data/thing_reference.dart";
import "package:things/feature/thing/data/thing_repository.dart";
import "package:things/flutter_essentials/library.dart";

// https://docs.flutter.dev/development/data-and-backend/state-mgmt/simple
class SearchService {
  // Static private reference to the instance
  static SearchService? _instance;

  // Singleton pattern
  factory SearchService() => _instance ??= SearchService._initialize();

  // Private constructor
  SearchService._initialize() {
    _sections = SearchSection.defaultSections().map((e) => ValueNotifier<SearchSection>(e)).toSet();
  }

  // late final Set<ValueNotifier<Section>> _sections;
  late final Set<ValueNotifier<SearchSection>> _sections;

  final ValueNotifier<List<String>> displayedThings = ValueNotifier<List<String>>([]);

  final ValueNotifier<String?> _searchText = ValueNotifier<String?>(null);

  final ValueNotifier<bool> invalidCaches = ValueNotifier<bool>(false);

  /// Invalidates the cache of all sections, so the next time the displayed things are updated, the matches are recalculated
  void invalidateSectionsCaches() {
    for (ValueNotifier<SearchSection> sectionNotifier in _sections) {
      sectionNotifier.value = sectionNotifier.value.copyWith(invalidCachedMatches: true);
    }
    invalidCaches.value = true;
  }

  void updateSection({required SearchSection updated, required bool recalculateMatchesAndUpdateDisplayedThings}) {
    ValueNotifier<SearchSection> sectionNotifier = _sections.firstWhere((element) => element.value.id == updated.id);
    // The cache is invalidated so the matches are recalculated
    sectionNotifier.value = updated.copyWith(invalidCachedMatches: recalculateMatchesAndUpdateDisplayedThings);
    if (recalculateMatchesAndUpdateDisplayedThings) updateDisplayedThings();
  }

  void switchEnabled(SearchSection section) {
    updateSection(updated: section.copyWith(enabled: !section.enabled), recalculateMatchesAndUpdateDisplayedThings: true);
  }

  /// With the sections registered in the service, it recalculates the displayed things
  void updateDisplayedThings() async {
    Debug.log("Updating displayed things", signature: "🔍 ");
    Set<SearchSection> sectionsWithUpdatedMatches = await SearchSection.getAllSectionsWithUpdatedInvalidatedMatches(sections: _sections.map((e) => e.value).toSet());
    // Theoretically, the cache is no longer invalid since it has been just recalculated
    invalidCaches.value = false;

    // Sections with different "sectionOf" use an AND operator with sections with other "sectionOf"
    // Sections with the same "sectionOf" use an OR operator with sections with the same "sectionOf"
    Set<Set<ThingFS>> filteredPerSection = {};
    for (SectionOf sectionOf in SectionOf.values) {
      Set<SearchSection> relatedSections = sectionsWithUpdatedMatches.where((element) => element.sectionOf == sectionOf && element.enabled == true && element.type == SectionType.filter).toSet();
      if (relatedSections.isNotEmpty) {
        Set<ThingFS> thingsWithSameSectionOf = {};
        for (SearchSection section in relatedSections) {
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

    for (SearchSection section in sectionsWithUpdatedMatches) {
      updateSection(
        updated: section.copyWith(displayedNumber: section.getDisplayedNumber(outOf: filtered)),
        recalculateMatchesAndUpdateDisplayedThings: false, // False because it just recalculated the matches
      );
    }

    // Now that the sections have been updated, we can filter by the search text
    String? searchText = _searchText.value;
    if (searchText.isNullOrEmpty) {
      displayedThings.value = filtered.map((e) => e.id!).toList();
    } else {
      List<ThingRef> suggestionsRef = ThingRepository().thingsSearch(searchText: searchText!, things: filtered, limit: 50);
      displayedThings.value = suggestionsRef.map((e) => e.thingId).toList();
    }
  }

  Set<SearchSection> _getSectionsData({SectionType? type}) {
    Iterable<ValueNotifier<SearchSection>> selected = {};
    if (type == null) {
      selected = _sections;
    } else {
      selected = _sections.where((element) => element.value.type == type);
    }
    return selected.map((e) => e.value).toSet();
  }

  List<List<String>> getGroupedSectionsData({SectionType? type}) {
    Set<SearchSection> sections = _getSectionsData(type: type);
    sections.removeWhere((element) => element.id == null);
    List<List<SearchSection>> splitSections = [];
    for (var section in sections) {
      if (splitSections.any((element) => element.first.sectionOf == section.sectionOf)) {
        splitSections.firstWhere((element) => element.first.sectionOf == section.sectionOf).add(section);
      } else {
        splitSections.add([section]);
      }
    }
    for (var element in splitSections) {
      element.sort((SearchSection a, SearchSection b) => a.sortIndex - b.sortIndex);
    }
    splitSections.sort((List<SearchSection> a, List<SearchSection> b) => a.first.sortIndex - b.first.sortIndex);
    return splitSections.map((e) => e.map((e) => e.id!).toList()).toList();
  }

  ValueNotifier<SearchSection> getSectionListenable({required String sectionId}) {
    return _sections.firstWhere((element) => element.value.id == sectionId);
  }

  void updateSearchText(String? value) {
    _searchText.value = value.trimAndSetNullIfEmpty;
    updateDisplayedThings();
  }
}
