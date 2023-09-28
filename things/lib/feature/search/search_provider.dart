import "package:flutter/material.dart";
import "package:things/feature/search/section/model/section_fs.dart";
import "package:things/feature/auth/logged_user_provider.dart";
import "package:things/feature/dependency/model/dependency_fs.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/feature/user/model/user_fs.dart";

// https://docs.flutter.dev/development/data-and-backend/state-mgmt/simple
class SearchProvider extends ChangeNotifier {
  SearchProvider(BuildContext context) {
    _sections = SectionFS.defaultSections(context).map((e) => ValueNotifier<SectionFS>(e)).toSet();
  }

  /// Internal, private state of the provider.
  late final Set<ValueNotifier<SectionFS>> _sections;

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

  ValueNotifier<SectionFS> getSectionListenable({required String sectionId}) {
    return _sections.firstWhere((element) => element.value.id == sectionId);
  }

}

// FROM EXAMPLE: https://docs.flutter.dev/development/data-and-backend/state-mgmt/simple#changenotifier
//
// /// The current total price of all items (assuming all items cost $42).
// int get totalPrice => _items.length * 42;
//
// /// Adds [item] to cart. This and [removeAll] are the only ways to modify the
// /// cart from the outside.
// void add(Item item) {
//   _items.add(item);
//   // This call tells the widgets that are listening to this model to rebuild.
//   notifyListeners();
// }
//
// /// Removes all items from the cart.
// void removeAll() {
//   _items.clear();
//   // This call tells the widgets that are listening to this model to rebuild.
//   notifyListeners();
// }

