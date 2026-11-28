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
/// A loose name ignores case, surrounding space, emoji, brackets and quotes, so "Personal (Tasks)" finds
/// "Personal (Tasks) 🧔🏽". It keeps accents and other symbols, so "Cafe" does not find "Café" and "C" does not find
/// "C++". The loose match must be unique. Assistants pass the id; people may type a name.
///
/// With [exactOnly], only an id or an exact name matches. Commands that delete or remove data use it, so a typo can
/// never pick another group. A loose match then fails and names the candidates with their ids.
GroupFS resolveGroup(String reference, ThingsLibrary library, {bool exactOnly = false}) {
  final GroupFS? byId = library.groups.where((GroupFS group) => group.id == reference).firstOrNull;
  if (byId != null) return byId;
  final List<GroupFS> byName = library.groups.where((GroupFS group) => group.name == reference).toList();
  if (byName.length == 1) return byName.single;
  final String loose = looseName(reference);
  final List<GroupFS> matches = byName.isNotEmpty
      ? byName
      : library.groups.where((GroupFS group) => loose.isNotEmpty && looseName(group.name ?? "") == loose).toList();
  if (exactOnly && byName.isEmpty && matches.isNotEmpty) {
    throw CliException(
      ErrorCode.groupNotFound,
      "No group is named exactly \"$reference\". This command deletes or removes data, so it needs the group's id or exact name. "
      "Did you mean ${matches.map(groupLabel).join(" or ")}?",
    );
  }
  if (matches.length == 1) return matches.single;
  if (matches.isEmpty) {
    final List<String> closest = _closestNames(loose, library.groups);
    throw CliException(
      ErrorCode.groupNotFound,
      "You have no group \"$reference\". ${closest.isEmpty ? "" : "Closest: ${closest.map((String n) => "\"$n\"").join(", ")}. "}"
      "Use `things groups` to see your groups.",
    );
  }
  throw CliException(
    ErrorCode.groupAmbiguous,
    "More than one of your groups matches \"$reference\". Use its id: ${matches.map(groupLabel).join(", ")}.",
  );
}

/// A group as people see it in messages: its name, then its id.
String groupLabel(GroupFS group) => "\"${group.name ?? "(no name)"}\" (${group.id})";

/// [name] in lower case and composed accents, with emoji, brackets, quotes and runs of space turned into one space.
String looseName(String name) => _composeAccents(name.toLowerCase())
    // Emoji and other pictographs (So), skin tones (Sk), joiners (Cf), variation selectors, the keycap mark,
    // brackets (Ps, Pe), quotes (Pi, Pf), dashes (Pd) and underscores (Pc).
    .replaceAll(RegExp(r"[\p{So}\p{Sk}\p{Cf}\u{FE0E}\u{FE0F}\u{20E3}\p{Ps}\p{Pe}\p{Pi}\p{Pf}\p{Pd}\p{Pc}\s]+", unicode: true), " ")
    .trim();

// Dart has no Unicode normalization. This composes the decomposed (NFD) forms of the lower-case Latin letters with
// an accent, the common case of a name typed on another system, so "e" + U+0301 equals "é".
String _composeAccents(String text) {
  if (!text.contains(RegExp(r"[\u0300-\u036F]"))) return text;
  return text.replaceAllMapped(
    RegExp(r"([aceinouy])([\u0300\u0301\u0302\u0303\u0308\u030A\u0327])"),
    (Match m) => _composed["${m[1]}${m[2]}"] ?? m[0]!,
  );
}

final Map<String, String> _composed = <String, String>{
  for (final (String letter, String mark, String composed) in <(String, String, String)>[
    ("a", "\u0300", "à"),
    ("a", "\u0301", "á"),
    ("a", "\u0302", "â"),
    ("a", "\u0303", "ã"),
    ("a", "\u0308", "ä"),
    ("a", "\u030A", "å"),
    ("c", "\u0327", "ç"),
    ("e", "\u0300", "è"),
    ("e", "\u0301", "é"),
    ("e", "\u0302", "ê"),
    ("e", "\u0308", "ë"),
    ("i", "\u0300", "ì"),
    ("i", "\u0301", "í"),
    ("i", "\u0302", "î"),
    ("i", "\u0308", "ï"),
    ("n", "\u0303", "ñ"),
    ("o", "\u0300", "ò"),
    ("o", "\u0301", "ó"),
    ("o", "\u0302", "ô"),
    ("o", "\u0303", "õ"),
    ("o", "\u0308", "ö"),
    ("u", "\u0300", "ù"),
    ("u", "\u0301", "ú"),
    ("u", "\u0302", "û"),
    ("u", "\u0308", "ü"),
    ("y", "\u0301", "ý"),
    ("y", "\u0308", "ÿ"),
  ])
    "$letter$mark": composed,
};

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
