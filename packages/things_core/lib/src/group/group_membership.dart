/// Who a write to a group's `members` adds, as `firestore.rules` counts it for a members list without duplicates.
///
/// The rules count a duplicated uid twice; the app writes a set, so its count always matches.
///
/// The rules let a write add a person only when that person allow-listed the writer, and check at most
/// [maxAddedPerWrite] added people per write (the rules language has no loops). Clients check the same
/// limit before they write, so a person sees a clear message instead of a refused write.
abstract final class GroupMembership {
  /// Keep equal to the number of checks in `addedMembersConsent` in `things/firestore.rules`.
  static const int maxAddedPerWrite = 5;

  /// The people in [after] who are not in [before], without the writer, who may always be a member.
  static Set<String> addedMembers({required Iterable<String> before, required Iterable<String> after, required String writerId}) {
    final Set<String> previous = before.toSet();
    return after.where((String uid) => uid != writerId && !previous.contains(uid)).toSet();
  }

  /// The people in [before] who are not in [after]. The writer counts: leaving the group removes the writer.
  static Set<String> removedMembers({required Iterable<String> before, required Iterable<String> after}) {
    final Set<String> next = after.toSet();
    return before.where((String uid) => !next.contains(uid)).toSet();
  }

  /// Whether a write from [before] to [after] adds more people than [maxAddedPerWrite].
  static bool addsTooMany({required Iterable<String> before, required Iterable<String> after, required String writerId}) {
    return addedMembers(before: before, after: after, writerId: writerId).length > maxAddedPerWrite;
  }
}
