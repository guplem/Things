import "package:things_core/src/dependency/dependency.dart";
import "package:things_core/src/thing/thing_fs.dart";

/// Finds a Thing by its group and its id.
///
/// A Thing id is unique only inside its group, so a lookup by id alone can return a Thing of another group.
class ThingLookup {
  final Map<(String, String), ThingFS> _byGroupAndId;

  /// A Thing with no id is left out: nothing can refer to it.
  ThingLookup(Iterable<ThingFS> things)
    : _byGroupAndId = <(String, String), ThingFS>{
        for (final ThingFS thing in things)
          if (thing.id != null) (thing.groupId, thing.id!): thing,
      };

  ThingFS? find({required String groupId, required String thingId}) => _byGroupAndId[(groupId, thingId)];

  /// The Thing that [dependency] requires, or null when it is missing (deleted, or the user lost access).
  ThingFS? requiredBy(Dependency dependency) => find(groupId: dependency.groupId, thingId: dependency.thingId);
}
