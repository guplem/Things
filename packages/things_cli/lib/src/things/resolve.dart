import "package:things_cli/src/cli_exception.dart";
import "package:things_cli/src/things/library.dart";
import "package:things_core/things_core.dart";

/// Finds a Thing from `groupId/thingId`, or from a bare `thingId` that is unique among the person's groups.
ThingFS resolveThing(String reference, ThingsLibrary library) {
  final List<String> parts = reference.split("/");
  final List<ThingFS> matches = library
      .sorted(
        library.things.where(
          (ThingFS thing) => parts.length == 2 ? thing.groupId == parts[0] && thing.id == parts[1] : parts.length == 1 && thing.id == reference,
        ),
      )
      .toList();
  if (matches.length == 1) return matches.single;
  if (matches.isEmpty) {
    throw CliException(ErrorCode.thingNotFound, "No Thing \"$reference\" in your groups. Use `things list` to see the ids.");
  }
  final String candidates = matches.map((ThingFS thing) => "${thing.groupId}/${thing.id}").join(", ");
  throw CliException(ErrorCode.thingAmbiguous, "The id \"$reference\" exists in more than one group. Use one of: $candidates.");
}

/// Finds one of the person's groups from its id or its exact name.
GroupFS resolveGroup(String reference, ThingsLibrary library) {
  final GroupFS? byId = library.groups.where((GroupFS group) => group.id == reference).firstOrNull;
  if (byId != null) return byId;
  final List<GroupFS> byName = library.groups.where((GroupFS group) => group.name == reference).toList();
  if (byName.length == 1) return byName.single;
  if (byName.isEmpty) {
    throw CliException(ErrorCode.groupNotFound, "You have no group \"$reference\". Use `things groups` to see your groups.");
  }
  final String candidates = byName.map((GroupFS group) => group.id).join(", ");
  throw CliException(ErrorCode.groupAmbiguous, "More than one of your groups is named \"$reference\". Use its id: $candidates.");
}

/// Resolves a comma-separated list of groups (ids or names) to their ids.
Set<String> resolveGroupList(String references, ThingsLibrary library) => references
    .split(",")
    .map((String reference) => reference.trim())
    .where((String reference) => reference.isNotEmpty)
    .map((String reference) => resolveGroup(reference, library).id!)
    .toSet();
