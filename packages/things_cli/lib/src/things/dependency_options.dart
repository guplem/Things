import "package:things_cli/src/cli_exception.dart";
import "package:things_cli/src/things/library.dart";
import "package:things_cli/src/things/resolve.dart";
import "package:things_core/things_core.dart";

/// [thing]'s dependencies after it gains one on each Thing of [references] (`groupId/thingId` or a unique id),
/// as the app's editor adds them. A Thing in another group of the person works too, as in the app.
Set<Dependency> dependenciesWithAdded(ThingFS thing, List<String> references, ThingsLibrary library) {
  ThingFS current = thing;
  for (final String reference in references) {
    final ThingFS required = resolveThing(reference, library);
    if (required.id == thing.id && required.groupId == thing.groupId) {
      throw const CliException(ErrorCode.dependencyCycle, "A Thing cannot depend on itself.");
    }
    current = current.copyWith(
      dependencies: ThingMutations.withDependencyOn(thing: current, required: required),
    );
  }
  return current.dependencies;
}

/// [thing]'s dependencies without the ones on [references]. It matches the stored dependency itself, so it also
/// removes a dependency on a Thing that no longer exists or that the person can no longer open.
Set<Dependency> dependenciesWithRemoved(ThingFS thing, List<String> references) {
  Set<Dependency> dependencies = thing.dependencies;
  for (final String reference in references) {
    final List<String> parts = reference.split("/");
    final List<Dependency> matches = dependencies
        .where((Dependency d) => parts.length == 2 ? d.groupId == parts[0] && d.thingId == parts[1] : d.thingId == reference)
        .toList();
    if (matches.isEmpty) {
      throw CliException(ErrorCode.dependencyNotFound, "${thing.nameFormatted} has no dependency on \"$reference\". `things show` lists them.");
    }
    if (matches.map((Dependency d) => d.groupId).toSet().length > 1) {
      throw CliException(ErrorCode.thingAmbiguous, "\"$reference\" matches dependencies in more than one group. Use groupId/thingId.");
    }
    dependencies = ThingMutations.withoutDependencyOn(
      thing: thing.copyWith(dependencies: dependencies),
      reference: matches.first.thingReference,
    );
  }
  return dependencies;
}

/// [needs] with the Needs of [add] and without those of [remove].
///
/// Each Need to add is a Need id or exact name of [group]: like the app's editor, the CLI offers only the Needs that the
/// Thing's group defines. Each Need to remove matches the value that the Thing stores first, so a Need that the group no
/// longer defines can still be removed; a Need that the Thing does not have fails.
Set<String> needsWithChanges(GroupFS group, Set<String> needs, {List<String> add = const <String>[], List<String> remove = const <String>[]}) {
  final Set<String> result = <String>{...needs, ...add.map((String reference) => _needIdOf(group, reference))};
  for (final String reference in remove) {
    final String id = needs.contains(reference) ? reference : _needIdOf(group, reference);
    if (!result.remove(id)) {
      throw CliException(ErrorCode.needNotFound, "The Thing has no Need \"$reference\". `things show` lists its Needs.");
    }
  }
  return result;
}

// The id of the Need [reference] (an id, or an exact name) of [group]. A name that more than one Need shares is never guessed.
String _needIdOf(GroupFS group, String reference) {
  final NeedDefinition? byId = group.getNeedById(reference);
  if (byId != null) return byId.id;
  final List<NeedDefinition> byName = group.needs.where((NeedDefinition n) => n.name == reference).toList();
  if (byName.length > 1) {
    throw CliException(
      ErrorCode.needAmbiguous,
      "More than one Need of ${groupLabel(group)} is named \"$reference\". Use its id: ${byName.map((NeedDefinition n) => n.id).join(", ")}.",
    );
  }
  if (byName.isEmpty) {
    throw CliException(
      ErrorCode.needNotFound,
      "${groupLabel(group)} has no Need with the id or exact name \"$reference\". `things group needs` lists them, and `things group add-need` adds one.",
    );
  }
  return byName.single.id;
}

/// The group of [thing] in [library]. The library holds every group of the person, so it is always there.
GroupFS groupOf(ThingFS thing, ThingsLibrary library) => library.groups.firstWhere((GroupFS group) => group.id == thing.groupId);
