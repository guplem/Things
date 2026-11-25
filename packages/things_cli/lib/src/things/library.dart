import "package:things_cli/src/cli_exception.dart";
import "package:things_cli/src/firestore/firestore_client.dart";
import "package:things_core/things_core.dart";

/// Everything that the Thing commands read: the person's user document, their groups, and the Things of those groups.
class ThingsLibrary {
  ThingsLibrary({required this.user, required this.userExists, required List<GroupFS> groups, required this.things})
    : groups = List<GroupFS>.unmodifiable(groups.toList()..sort((GroupFS a, GroupFS b) => _byName(a.name, a.id!, b.name, b.id!)));

  final UserFS user;

  /// Whether the user document exists. The app creates it at the first login; until then [user] holds the defaults.
  final bool userExists;

  /// The person's groups, sorted by name.
  final List<GroupFS> groups;

  /// Every Thing of [groups], including deleted ones, as the app keeps them.
  final Set<ThingFS> things;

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
  LibraryLoader({required this.firestore, required this.uid});

  final FirestoreClient firestore;
  final String uid;

  Future<ThingsLibrary> load() async {
    final Future<RemoteDocument?> userRequest = firestore.getDocument("users/$uid");
    // The security rules allow a group read only to its members, so the query must filter on members.
    final Future<List<RemoteDocument>> groupsRequest = firestore.runQuery(
      FirestoreClient.arrayContainsQuery(collectionId: "groups", field: "members", value: uid),
    );
    final RemoteDocument? userDocument = await userRequest;
    final List<GroupFS> groups = (await groupsRequest)
        .map((RemoteDocument d) => _decode(d, (Map<String, Object?> map) => GroupFSMapper.fromMap(map), <String, Object?>{"id": d.id}))
        .toList();
    final List<List<RemoteDocument>> thingLists = await Future.wait(
      groups.map((GroupFS group) => firestore.listDocuments("groups/${group.id}/things")),
    );

    final Set<ThingFS> things = <ThingFS>{};
    for (int i = 0; i < groups.length; i++) {
      for (final RemoteDocument document in thingLists[i]) {
        things.add(
          // The core reads the legacy fields of old documents exactly as the app does.
          _decode(document, (Map<String, Object?> map) => thingFromStored(map, id: document.id, groupId: groups[i].id!), <String, Object?>{}),
        );
      }
    }

    final UserFS user = userDocument == null
        ? UserFS(id: uid)
        : _decode(userDocument, (Map<String, Object?> map) => UserFSMapper.fromMap(map), <String, Object?>{"id": uid});
    return ThingsLibrary(user: user, userExists: userDocument != null, groups: groups, things: things);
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
