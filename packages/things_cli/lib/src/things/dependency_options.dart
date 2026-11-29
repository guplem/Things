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

/// [needs] with the Needs of [add] and without those of [remove]. Each one is a Need id or exact name of [group]:
/// like the app's editor, the CLI offers only the Needs that the Thing's group defines.
Set<String> needsWithChanges(GroupFS group, Set<String> needs, {List<String> add = const <String>[], List<String> remove = const <String>[]}) {
  String idOf(String reference) {
    final NeedDefinition? need = group.getNeedById(reference) ?? group.needs.where((NeedDefinition n) => n.name == reference).firstOrNull;
    if (need == null) {
      throw CliException(
        ErrorCode.needNotFound,
        "${groupLabel(group)} has no Need with the id or exact name \"$reference\". `things group needs` lists them, and `things group add-need` adds one.",
      );
    }
    return need.id;
  }

  return <String>{...needs, ...add.map(idOf)}..removeAll(remove.map(idOf));
}

/// The group of [thing] in [library]. The library holds every group of the person, so it is always there.
GroupFS groupOf(ThingFS thing, ThingsLibrary library) => library.groups.firstWhere((GroupFS group) => group.id == thing.groupId);
