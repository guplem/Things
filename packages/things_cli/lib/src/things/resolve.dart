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

/// Finds one of the person's groups from its id, its exact name, or a loose name.
///
/// A loose name ignores case, surrounding space, emoji and symbols, so "Personal (Tasks)" finds
/// "Personal (Tasks) 🧔🏽". The loose match must be unique. Assistants pass the id; people may type a name.
GroupFS resolveGroup(String reference, ThingsLibrary library) {
  final GroupFS? byId = library.groups.where((GroupFS group) => group.id == reference).firstOrNull;
  if (byId != null) return byId;
  final List<GroupFS> byName = library.groups.where((GroupFS group) => group.name == reference).toList();
  if (byName.length == 1) return byName.single;
  final String loose = looseName(reference);
  final List<GroupFS> matches = byName.isNotEmpty
      ? byName
      : library.groups.where((GroupFS group) => loose.isNotEmpty && looseName(group.name ?? "") == loose).toList();
  if (matches.length == 1) return matches.single;
  if (matches.isEmpty) {
    final List<String> closest = _closestNames(loose, library.groups);
    throw CliException(
      ErrorCode.groupNotFound,
      "You have no group \"$reference\". ${closest.isEmpty ? "" : "Closest: ${closest.map((String n) => "\"$n\"").join(", ")}. "}"
      "Use `things groups` to see your groups.",
    );
  }
  final String candidates = matches.map((GroupFS group) => "${group.id} (\"${group.name}\")").join(", ");
  throw CliException(ErrorCode.groupAmbiguous, "More than one of your groups matches \"$reference\". Use its id: $candidates.");
}

/// [name] in lower case, with every run of characters that are not letters or digits turned into one space.
String looseName(String name) => name.toLowerCase().replaceAll(RegExp(r"[^\p{L}\p{N}]+", unicode: true), " ").trim();

// The names (at most 3) whose loose form is the fewest edits away from [loose].
List<String> _closestNames(String loose, List<GroupFS> groups) {
  final List<(int, String)> scored = <(int, String)>[
    for (final GroupFS group in groups)
      if (group.name != null) (_editDistance(loose, looseName(group.name!)), group.name!),
  ]..sort(((int, String) a, (int, String) b) => a.$1 != b.$1 ? a.$1.compareTo(b.$1) : a.$2.compareTo(b.$2));
  return scored.take(3).map(((int, String) entry) => entry.$2).toList();
}

int _editDistance(String a, String b) {
  List<int> previous = List<int>.generate(b.length + 1, (int i) => i);
  for (int i = 1; i <= a.length; i++) {
    final List<int> current = <int>[i, ...List<int>.filled(b.length, 0)];
    for (int j = 1; j <= b.length; j++) {
      final int cost = a.codeUnitAt(i - 1) == b.codeUnitAt(j - 1) ? 0 : 1;
      current[j] = <int>[previous[j] + 1, current[j - 1] + 1, previous[j - 1] + cost].reduce((int x, int y) => x < y ? x : y);
    }
    previous = current;
  }
  return previous[b.length];
}

/// Resolves a comma-separated list of groups (ids or names) to their ids.
Set<String> resolveGroupList(String references, ThingsLibrary library) => references
    .split(",")
    .map((String reference) => reference.trim())
    .where((String reference) => reference.isNotEmpty)
    .map((String reference) => resolveGroup(reference, library).id!)
    .toSet();
