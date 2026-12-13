import "package:meta/meta.dart";
import "package:things_core/src/dependency/dependency.dart";
import "package:things_core/src/thing/thing_fs.dart";

/// Finds a Thing by its group and its id.
///
/// A Thing id is unique only inside its group, so a lookup by id alone can return a Thing of another group.
///
/// The constructor walks every Thing. A caller that checks many Things builds one lookup and passes it to each check,
/// or the cost grows with the square of the library (issues #40 and #110).
class ThingLookup {
  /// How many lookups the program has built. A test reads it to pin that one call builds one lookup for the whole library.
  @visibleForTesting
  static int buildCount = 0;

  final Map<(String, String), ThingFS> _byGroupAndId;

  // Kept only for [isBuiltFrom].
  final Iterable<ThingFS> _things;

  /// A Thing with no id is left out: nothing can refer to it.
  ThingLookup(Iterable<ThingFS> things)
    : _things = things,
      _byGroupAndId = <(String, String), ThingFS>{
        for (final ThingFS thing in things)
          if (thing.id != null) (thing.groupId, thing.id!): thing,
      } {
    buildCount++;
  }

  /// Whether this lookup was built from the object [things]. A method that takes both `allThings` and a lookup asserts
  /// it: a lookup of other Things would answer for them, and nothing in the result would show it.
  ///
  /// It compares the object, not the content. So build the lookup from the same set that you pass as `allThings`, and
  /// build a new lookup after that set changes.
  bool isBuiltFrom(Iterable<ThingFS> things) => identical(_things, things);

  ThingFS? find({required String groupId, required String thingId}) => _byGroupAndId[(groupId, thingId)];

  /// The Thing that [dependency] requires, or null when it is missing (deleted, or the user lost access).
  ThingFS? requiredBy(Dependency dependency) => find(groupId: dependency.groupId, thingId: dependency.thingId);
}
