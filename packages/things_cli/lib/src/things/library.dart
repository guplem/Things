import "dart:collection";

import "package:things_cli/src/cli_exception.dart";
import "package:things_cli/src/firestore/firestore_client.dart";
import "package:things_cli/src/time/run_zone.dart";
import "package:things_core/things_core.dart";

/// Everything that the Thing commands read: the person's user document, their groups, and the Things of those groups.
class ThingsLibrary {
  ThingsLibrary({
    required this.user,
    required this.userExists,
    required List<GroupFS> groups,
    required Set<ThingFS> things,
    this.updateTimes = const <String, String>{},
  }) : things = UnmodifiableSetView<ThingFS>(things),
       groups = List<GroupFS>.unmodifiable(groups.toList()..sort((GroupFS a, GroupFS b) => _byName(a.name, a.id!, b.name, b.id!)));

  final UserFS user;

  /// Whether the user document exists. The app creates it at the first login; until then [user] holds the defaults.
  final bool userExists;

  /// The person's groups, sorted by name.
  final List<GroupFS> groups;

  /// Every Thing of [groups], including deleted ones, as the app keeps them. It refuses every change, so [lookup] stays true.
  final Set<ThingFS> things;

  /// Finds a Thing of [things] by group and id.
  ///
  /// The library builds it once, at the first use, and every check of the command shares it. A lookup walks every Thing,
  /// so one lookup per Thing shown makes the cost grow with the square of the library. [things] cannot change, so the
  /// lookup never goes stale.
  late final ThingLookup lookup = ThingLookup(things);

  /// The update time of the user document and of each loaded group and Thing, by document path (for example `groups/g1/things/t1`).
  /// A write that rewrites a list from a loaded copy sends it as a precondition, so a change in between is not lost.
  final Map<String, String> updateTimes;

  /// The name of the Need [needId] of the group [groupId], or null when the group does not define it.
  String? groupNeedName(String groupId, String needId) => groups.where((GroupFS group) => group.id == groupId).firstOrNull?.getNeedById(needId)?.name;

  String? updateTimeOf(ThingFS thing) => updateTimes["groups/${thing.groupId}/things/${thing.id}"];

  String? groupName(String groupId) => groups.where((GroupFS g) => g.id == groupId).firstOrNull?.name;

  /// Sorts Things by group name, then by Thing name, so every command prints them in the same order.
  List<ThingFS> sorted(Iterable<ThingFS> selection) {
    final Map<String, int> groupOrder = <String, int>{for (int i = 0; i < groups.length; i++) groups[i].id!: i};
    return selection.toList()..sort((ThingFS a, ThingFS b) {
      final int byGroup = (groupOrder[a.groupId] ?? groups.length).compareTo(groupOrder[b.groupId] ?? groups.length);
      return byGroup != 0 ? byGroup : _byName(a.name, a.id!, b.name, b.id!);
    });
  }

  static int _byName(String? nameA, String idA, String? nameB, String idB) {
    final int byName = (nameA ?? "").toLowerCase().compareTo((nameB ?? "").toLowerCase());
    return byName != 0 ? byName : idA.compareTo(idB);
  }
}

/// Loads a [ThingsLibrary] with one request for the user, one for the groups, and one list per group (in parallel).
class LibraryLoader {
  LibraryLoader({required this.firestore, required this.uid, required this.zone});

  final FirestoreClient firestore;
  final String uid;

  /// The zone of the run. Every date is in it, so the core reads days, hours and weekdays in that zone.
  final RunZone zone;

  Future<ThingsLibrary> load() async {
    final Future<RemoteDocument?> userRequest = firestore.getDocument("users/$uid");
    // The security rules allow a group read only to its members, so the query must filter on members.
    final Future<List<RemoteDocument>> groupsRequest = firestore.runQuery(
      FirestoreClient.arrayContainsQuery(collectionId: "groups", field: "members", value: uid),
    );
    final RemoteDocument? userDocument = await userRequest;
    final List<RemoteDocument> groupDocuments = await groupsRequest;
    final Map<String, String> updateTimes = <String, String>{
      if (userDocument?.updateTimeText != null) userDocument!.path: userDocument.updateTimeText!,
      for (final RemoteDocument document in groupDocuments)
        if (document.updateTimeText != null) document.path: document.updateTimeText!,
    };
    final List<GroupFS> groups = groupDocuments
        .map((RemoteDocument d) => _decode(d, (Map<String, Object?> map) => GroupFSMapper.fromMap(map), <String, Object?>{"id": d.id}))
        .toList();
    final List<List<RemoteDocument>> thingLists = await Future.wait(
      groups.map((GroupFS group) => firestore.listDocuments("groups/${group.id}/things")),
    );

    final Set<ThingFS> things = <ThingFS>{};
    for (int i = 0; i < groups.length; i++) {
      for (final RemoteDocument document in thingLists[i]) {
        if (document.updateTimeText != null) updateTimes[document.path] = document.updateTimeText!;
        things.add(
          // The core reads the legacy fields of old documents exactly as the app does.
          _decode(document, (Map<String, Object?> map) {
            return thingInZone(thingFromStored(map, id: document.id, groupId: groups[i].id!, parseDate: zone.parseStored), zone);
          }, <String, Object?>{}),
        );
      }
    }

    final UserFS user = userDocument == null
        ? UserFS(id: uid)
        : _decode(userDocument, (Map<String, Object?> map) {
            return userInZone(UserFSMapper.fromMap(map), zone);
          }, <String, Object?>{"id": uid});
    return ThingsLibrary(user: user, userExists: userDocument != null, groups: groups, things: things, updateTimes: updateTimes);
  }

  T _decode<T>(RemoteDocument document, T Function(Map<String, Object?> map) fromMap, Map<String, Object?> pathFields) {
    try {
      return fromMap(<String, Object?>{..._storedForm(document.data) as Map<String, Object?>, ...pathFields});
    } on Object {
      throw CliException(ErrorCode.dataInvalid, "Cannot read the stored document ${document.path}. Its fields do not match the app's format.");
    }
  }

  // The app stores dates as ISO strings. A Firestore timestamp would decode to a DateTime, so turn it into the stored form too.
  static Object? _storedForm(Object? value) {
    if (value is DateTime) return value.toUtc().toIso8601String();
    if (value is Map<String, Object?>) return value.map((String key, Object? item) => MapEntry<String, Object?>(key, _storedForm(item)));
    if (value is List<Object?>) return value.map(_storedForm).toList();
    return value;
  }
}
