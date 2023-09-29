import "package:flutter/material.dart";
import "package:things/feature/search/section/model/section_fs.dart";
import "package:things/feature/auth/logged_user_provider.dart";
import "package:things/feature/dependency/model/dependency_fs.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/feature/user/model/user_fs.dart";

// https://docs.flutter.dev/development/data-and-backend/state-mgmt/simple
class SearchProvider {
  SearchProvider({required Set<SectionFS> sections}) {
    _sections = sections.map((e) => ValueNotifier<SectionFS>(e)).toSet();
  }

  // late final Set<ValueNotifier<SectionFS>> _sections;
  late final Set<ValueNotifier<SectionFS>> _sections;

  // ValueNotifier<Color> get color => _color; // A way to share the state of the provider without allowing direct modifications.
  // final ValueNotifier<Color> _color = ValueNotifier<Color>(Colors.green); // Internal, private state of the provider.

  ValueNotifier<Set<ThingFS>> get displayedThings => _displayedThings; // A way to share the state of the provider without allowing direct modifications.
  final ValueNotifier<Set<ThingFS>> _displayedThings = ValueNotifier<Set<ThingFS>>({}); // Internal, private state of the provider.

  void updateSection({required SectionFS updated}) {
    ValueNotifier<SectionFS> sectionNotifier = _sections.firstWhere((element) => element.value.id == updated.id);
    sectionNotifier.value = updated.copyWith(invalidCache: true);
    updateDisplayedThings();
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

    _displayedThings.value = await SectionFS.getMatchingAny(invalidateAllCaches: invalidateAllCaches, thingsToMatch: thingsToMatch, sections: sections, user: user, date: date, allThings: allThings, allDependencies: allDependencies, thingsThatAreRequiredByAnyOtherThing: thingsThatAreRequiredByAnyOtherThing);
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

}
