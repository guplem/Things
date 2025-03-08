import "package:flutter/material.dart";
import "package:things/feature/auth/logged_user_service.dart";
import "package:things/feature/dependency/data/dependency.dart";
import "package:things/feature/search/section/model/search_section.dart";
import "package:things/feature/thing/data/thing_fs.dart";
import "package:things/feature/thing/data/thing_reference.dart";
import "package:things/feature/thing/data/thing_repository.dart";
import "package:things/feature/user/data/user_fs.dart";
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
    updateDisplayedThings();
  }

  // late final Set<ValueNotifier<Section>> _sections;
  late final Set<ValueNotifier<SearchSection>> _sections;

  // TODO: Check if this "protection" makes any sense
  ValueNotifier<List<ThingFS>> get displayedThings => _displayedThings; // A way to share the state of the provider without allowing direct modifications.
  final ValueNotifier<List<ThingFS>> _displayedThings = ValueNotifier<List<ThingFS>>([]); // Internal, private state of the provider.

  final ValueNotifier<String?> _searchText = ValueNotifier<String?>(null);

  void updateSection({required SearchSection updated, bool invalidateCacheAndUpdateDisplayedThings = true}) {
    ValueNotifier<SearchSection> sectionNotifier = _sections.firstWhere((element) => element.value.id == updated.id);
    sectionNotifier.value = updated.copyWith(invalidCache: invalidateCacheAndUpdateDisplayedThings);
    if (invalidateCacheAndUpdateDisplayedThings) updateDisplayedThings();
  }

  void switchEnabled(SearchSection section) {
    updateSection(updated: section.copyWith(enabled: !section.enabled));
  }

  void updateDisplayedThings({bool invalidateAllCaches = false, Set<ThingFS>? thingsToMatch, UserFS? user, DateTime? date, Set<ThingFS>? allThings, Set<Dependency>? allDependencies, Set<ThingFS>? thingsThatAreRequiredByAnyOtherThing, Set<SearchSection>? sections}) async {
    date ??= DateTime.now();
    user ??= LoggedUserService().userNotifier.value!;
    allDependencies ??= ThingRepository().allDependencies;
    allThings ??= ThingRepository().data;
    thingsToMatch ??= allThings;
    thingsThatAreRequiredByAnyOtherThing ??= ThingFS.getThoseThatAreRequiredByOtherThings(allDependencies: allDependencies, allThings: allThings);
    sections ??= _sections.map((e) => e.value).toSet();

    Set<SearchSection> sectionsWithUpdatedMatches = await SearchSection.getAllSectionsWithUpdatedMatches(
        invalidateAllCaches: invalidateAllCaches, thingsToMatch: thingsToMatch, sections: sections, user: user, date: date, allThings: allThings, allDependencies: allDependencies, thingsThatAreRequiredByAnyOtherThing: thingsThatAreRequiredByAnyOtherThing);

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
        updated: section.copyWith(displayedNumber: section.calculateDisplayedNumber(outOf: filtered)),
        invalidateCacheAndUpdateDisplayedThings: false,
      );
    }

    String? searchText = _searchText.value;
    if (searchText == null) {
      _displayedThings.value = filtered.toList();
    } else {
      List<ThingRef> suggestionsRef = ThingRepository().thingsSearch(searchText: searchText, things: filtered, limit: 50);
      _displayedThings.value = ThingRepository().data.where((element) => suggestionsRef.any((elementRef) => elementRef.thingId == element.id)).toList();
    }
  }

  Set<SearchSection> getSectionsData({SectionType? type}) {
    Iterable<ValueNotifier<SearchSection>> selected = {};
    if (type == null) {
      selected = _sections;
    } else {
      selected = _sections.where((element) => element.value.type == type);
    }
    return selected.map((e) => e.value).toSet();
  }

  List<List<String>> getGroupedSectionsData({SectionType? type}) {
    Set<SearchSection> sections = getSectionsData(type: type);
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
