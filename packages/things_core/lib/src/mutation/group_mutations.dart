import "package:things_core/src/group/group_fs.dart";
import "package:things_core/src/group/need_definition.dart";

/// The pure part of each change to a group document. See `ThingMutations` for the conventions.
///
/// A group write sends only what the person changed, never a copy of the whole group: another member may
/// have changed the group since this client read it, and a stale `members` list would re-add a removed
/// person. `firestore.rules` refuses such a re-add when that person did not allow-list the writer.
/// Clients change `members` with array transforms (see `GroupMembership`), not with these fields.
abstract final class GroupMutations {
  static const List<String> _editableKeys = <String>["name", "description", "needs"];

  /// The stored fields among name, description and needs that differ between [before] and [after].
  static Map<String, dynamic> changedFields({required GroupFS before, required GroupFS after}) {
    final Map<String, dynamic> old = before.toMap();
    final Map<String, dynamic> updated = after.toMap();
    return <String, dynamic>{
      for (final String key in _editableKeys)
        if (!_sameStoredValue(old[key], updated[key])) key: updated[key],
    };
  }

  /// The stored form of one Need, to add it with an array union of the group's `needs`.
  static Map<String, dynamic> need(NeedDefinition need) => need.toMap();

  static bool _sameStoredValue(Object? a, Object? b) {
    if (a is List && b is List) {
      if (a.length != b.length) return false;
      for (int i = 0; i < a.length; i++) {
        if (!_sameStoredValue(a[i], b[i])) return false;
      }
      return true;
    }
    if (a is Map && b is Map) {
      if (a.length != b.length) return false;
      return a.keys.every((Object? key) => b.containsKey(key) && _sameStoredValue(a[key], b[key]));
    }
    return a == b;
  }
}
