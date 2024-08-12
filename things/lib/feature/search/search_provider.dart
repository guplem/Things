import "package:flutter/material.dart";
import "package:things/feature/search/section/model/section_fs.dart";
import "package:things/feature/auth/logged_user_provider.dart";
import "package:things/feature/dependency/data/dependency_fs.dart";
import "package:things/feature/thing/data/thing_repository.dart";
import "package:things/feature/thing/data/thing_fs.dart";
import "package:things/feature/user/data/user_fs.dart";
import "package:things/flutter_essentials/library.dart";

// https://docs.flutter.dev/development/data-and-backend/state-mgmt/simple
class SearchProvider {
  SearchProvider({required Set<SectionFS> sections}) {
    _sections = sections.map((e) => ValueNotifier<SectionFS>(e)).toSet();
    updateDisplayedThings();
  }

  // late final Set<ValueNotifier<SectionFS>> _sections;
  late final Set<ValueNotifier<SectionFS>> _sections;

  ValueNotifier<List<ThingFS>> get displayedThings => _displayedThings; // A way to share the state of the provider without allowing direct modifications.
  final ValueNotifier<List<ThingFS>> _displayedThings = ValueNotifier<List<ThingFS>>([]); // Internal, private state of the provider.

  final ValueNotifier<String?> _searchText = ValueNotifier<String?>(null);

  void updateSection({required SectionFS updated, bool invalidateCacheAndUpdateDisplayedThings = true}) {
    ValueNotifier<SectionFS> sectionNotifier = _sections.firstWhere((element) => element.value.id == updated.id);
    sectionNotifier.value = updated.copyWith(invalidCache: invalidateCacheAndUpdateDisplayedThings);
    if (invalidateCacheAndUpdateDisplayedThings) updateDisplayedThings();
  }

  void switchEnabled(SectionFS section) {
    updateSection(updated: section.copyWith(enabled: !section.enabled));
  }

  void updateDisplayedThings({bool invalidateAllCaches = false, Set<ThingFS>? thingsToMatch, UserFS? user, DateTime? date, Set<ThingFS>? allThings, Set<DependencyFS>? allDependencies, Set<ThingFS>? thingsThatAreRequiredByAnyOtherThing, Set<SectionFS>? sections}) async {
    date ??= DateTime.now();
    user ??= LoggedUserProvider.instance.user;
    allDependencies ??= LoggedUserProvider.instance.dependencies;
    allThings ??= LoggedUserProvider.instance.things;
    thingsToMatch ??= allThings;
    thingsThatAreRequiredByAnyOtherThing ??= ThingFS.getThoseThatAreRequiredByOtherThings(allDependencies: allDependencies, allThings: allThings);
    sections ??= _sections.map((e) => e.value).toSet();

    Set<SectionFS> sectionsWithUpdatedMatches = await SectionFS.getAllSectionsWithUpdatedMatches(
        invalidateAllCaches: invalidateAllCaches, thingsToMatch: thingsToMatch, sections: sections, user: user, date: date, allThings: allThings, allDependencies: allDependencies, thingsThatAreRequiredByAnyOtherThing: thingsThatAreRequiredByAnyOtherThing);

    // Sections with different "sectionOf" use an AND operator with sections with other "sectionOf"
    // Sections with the same "sectionOf" use an OR operator with sections with the same "sectionOf"
    Set<Set<ThingFS>> filteredPerSection = {};
    for (SectionOf sectionOf in SectionOf.values) {
      Set<SectionFS> relatedSections = sectionsWithUpdatedMatches.where((element) => element.sectionOf == sectionOf && element.enabled == true && element.type == SectionType.filter).toSet();
      if (relatedSections.isNotEmpty) {
        Set<ThingFS> thingsWithSameSectionOf = {};
        for (SectionFS section in relatedSections) {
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

    for (SectionFS section in sectionsWithUpdatedMatches) {
      updateSection(
        updated: section.copyWith(displayedNumber: section.calculateDisplayedNumber(outOf: filtered)),
        invalidateCacheAndUpdateDisplayedThings: false,
      );
    }
    _displayedThings.value = _getSortedResults(things: filtered);
  }

  Set<SectionFS> getSectionsData({SectionType? type}) {
    Iterable<ValueNotifier<SectionFS>> selected = {};
    if (type == null) {
      selected = _sections;
    } else {
      selected = _sections.where((element) => element.value.type == type);
    }
    return selected.map((e) => e.value).toSet();
  }

  List<List<String>> getGroupedSectionsData({SectionType? type}) {
    Set<SectionFS> sections = getSectionsData(type: type);
    sections.removeWhere((element) => element.id == null);
    List<List<SectionFS>> splitSections = [];
    for (var section in sections) {
      if (splitSections.any((element) => element.first.sectionOf == section.sectionOf)) {
        splitSections.firstWhere((element) => element.first.sectionOf == section.sectionOf).add(section);
      } else {
        splitSections.add([section]);
      }
    }
    for (var element in splitSections) {
      element.sort((SectionFS a, SectionFS b) => a.sortIndex - b.sortIndex);
    }
    splitSections.sort((List<SectionFS> a, List<SectionFS> b) => a.first.sortIndex - b.first.sortIndex);
    return splitSections.map((e) => e.map((e) => e.id!).toList()).toList();
  }

  ValueNotifier<SectionFS> getSectionListenable({required String sectionId}) {
    return _sections.firstWhere((element) => element.value.id == sectionId);
  }

  List<ThingFS> _getSortedResults({required Set<ThingFS> things}) {
    String? searchText = _searchText.value;
    if (searchText == null) return things.toList();
    return ThingRepository().thingsSearch(searchText: searchText, things: things, limit: 50);
  }

  void updateSearchText(String? value) {
    _searchText.value = value.trimAndSetNullIfEmpty;
    updateDisplayedThings();
  }
}
