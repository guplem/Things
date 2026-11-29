import "package:things_cli/src/commands/things_command.dart";
import "package:things_cli/src/firestore/firestore_client.dart";
import "package:things_cli/src/things/thing_view.dart";

class GroupsCommand extends ThingsCommand {
  GroupsCommand(super.context, {required super.jsonMode});

  @override
  String get name => "groups";

  // Never loads the person's Things, so it needs no zone. It lists group names only, with no Thing and no date.
  @override
  bool get needsTimeZone => false;

  @override
  String get description => "List the groups that you are a member of.";

  @override
  Future<CommandOutput> execute() async {
    final FirestoreClient client = firestore();
    final String uid = session.credentials.uid;
    // The security rules allow a group read only to its members, so the query must filter on members.
    final List<RemoteDocument> documents = await client.runQuery(
      FirestoreClient.arrayContainsQuery(collectionId: "groups", field: "members", value: uid),
    );
    final List<({String id, String? name})> groups =
        documents.map((RemoteDocument document) => (id: document.id, name: document.data["name"] as String?)).toList()
          ..sort((({String id, String? name}) a, ({String id, String? name}) b) {
            final int byName = (a.name ?? "").toLowerCase().compareTo((b.name ?? "").toLowerCase());
            return byName != 0 ? byName : a.id.compareTo(b.id);
          });

    final String? instanceUrl = session.credentials.instanceUrl;
    return CommandOutput(
      json: <String, Object?>{
        "groups": groups
            .map(
              (({String id, String? name}) group) => <String, Object?>{"id": group.id, "name": group.name, "url": ?groupUrl(instanceUrl, group.id)},
            )
            .toList(),
      },
      text: groups.isEmpty
          ? "You are not a member of any group."
          : groups.map((({String id, String? name}) group) => "${group.id}  ${group.name ?? "(no name)"}").join("\n"),
    );
  }
}
