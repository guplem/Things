import "package:things_cli/src/cli_exception.dart";
import "package:things_cli/src/things/library.dart";
import "package:things_cli/src/things/resolve.dart";
import "package:things_core/things_core.dart";

/// The `--dependency-rule` names of each completion rule, the same words as `things list --state`.
const Map<String, FinishedStatus> dependencyRules = <String, FinishedStatus>{
  "fully-finished": FinishedStatus.fullyFinished,
  "temporarily-finished": FinishedStatus.temporallyFinished,
};

/// Fails with a usage error when two options give one Thing two rules: `--depends-on` and `--depends-on-fully`, or
/// `--dependency-rule` and `--depends-on-fully`. It compares the references as written.
void checkDependencyOptions({required List<String> dependsOn, required List<String> dependsOnFully, List<String> rules = const <String>[]}) {
  final Set<String> ruled = <String>{for (final String rule in rules) rule.contains("=") ? rule.substring(0, rule.lastIndexOf("=")) : rule};
  final List<String> both = dependsOnFully.where((String reference) => dependsOn.contains(reference) || ruled.contains(reference)).toList();
  if (both.isNotEmpty) {
    throw CliException(
      ErrorCode.usage,
      "Give each dependency one rule: ${both.join(", ")} appears in --depends-on-fully and in --depends-on or --dependency-rule.",
      exitCode: 64,
    );
  }
}

/// [thing]'s dependencies after it gains one on each Thing of [references] (`groupId/thingId` or a unique id),
/// as the app's editor adds them. A Thing in another group of the person works too, as in the app.
///
/// With [completionCriteria] fully finished, an existing dependency on the same Thing also gets that rule, as the
/// app's switch sets it. With the default rule, an existing dependency keeps its own rule.
Set<Dependency> dependenciesWithAdded(
  ThingFS thing,
  List<String> references,
  ThingsLibrary library, {
  FinishedStatus completionCriteria = FinishedStatus.temporallyFinished,
}) {
  ThingFS current = thing;
  for (final String reference in references) {
    final ThingFS required = resolveThing(reference, library);
    if (required.id == thing.id && required.groupId == thing.groupId) {
      throw const CliException(ErrorCode.dependencyCycle, "A Thing cannot depend on itself.");
    }
    Set<Dependency> dependencies = ThingMutations.withDependencyOn(thing: current, required: required, completionCriteria: completionCriteria);
    if (completionCriteria == FinishedStatus.fullyFinished) {
      dependencies = ThingMutations.withDependencyCriterion(
        thing: current.copyWith(dependencies: dependencies),
        reference: required.asRef(),
        completionCriteria: completionCriteria,
      );
    }
    current = current.copyWith(dependencies: dependencies);
  }
  return current.dependencies;
}

/// [thing]'s dependencies without the ones on [references]. It matches the stored dependency itself, so it also
/// removes a dependency on a Thing that no longer exists or that the person can no longer open.
Set<Dependency> dependenciesWithRemoved(ThingFS thing, List<String> references) {
  Set<Dependency> dependencies = thing.dependencies;
  for (final String reference in references) {
    dependencies = ThingMutations.withoutDependencyOn(
      thing: thing.copyWith(dependencies: dependencies),
      reference: _storedDependency(thing, dependencies, reference).thingReference,
    );
  }
  return dependencies;
}

/// [thing]'s dependencies with the rules of [rules] (`<thing>=<rule>`, see [dependencyRules]). Like a removal, it
/// matches the stored dependency itself, so it also works for a Thing that no longer exists.
Set<Dependency> dependenciesWithRules(ThingFS thing, List<String> rules) {
  Set<Dependency> dependencies = thing.dependencies;
  for (final String rule in rules) {
    final int separator = rule.lastIndexOf("=");
    final FinishedStatus? criteria = separator < 0 ? null : dependencyRules[rule.substring(separator + 1)];
    if (criteria == null) {
      throw CliException(
        ErrorCode.usage,
        "--dependency-rule \"$rule\" must be <thing>=<rule>, where the rule is ${dependencyRules.keys.join(" or ")}.",
        exitCode: 64,
      );
    }
    dependencies = ThingMutations.withDependencyCriterion(
      thing: thing.copyWith(dependencies: dependencies),
      reference: _storedDependency(thing, dependencies, rule.substring(0, separator)).thingReference,
      completionCriteria: criteria,
    );
  }
  return dependencies;
}

// The dependency of [dependencies] on [reference] (`groupId/thingId`, or a thingId that only one dependency has).
Dependency _storedDependency(ThingFS thing, Set<Dependency> dependencies, String reference) {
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
  return matches.first;
}

/// A warning for each Thing that depends on [thing] fully finished, but that can never start because [thing] (in
/// its new form) repeats forever. The app's Thing page shows the same warning, and saves anyway.
List<String> dependantWarnings(ThingFS thing, ThingsLibrary library) {
  final Set<ThingFS> allThings = <ThingFS>{...library.things.where((ThingFS t) => !(t.id == thing.id && t.groupId == thing.groupId)), thing};
  final Iterable<ThingFS> blocked = thing.getDependantsBlockedBecauseRequireThisThingToBeFullyFinished(allThings: allThings).values;
  return <String>[
    for (final ThingFS dependant in library.sorted(blocked.where((ThingFS t) => t.deletionDate == null).toSet()))
      "${dependant.nameFormatted} (${dependant.groupId}/${dependant.id}) needs ${thing.nameFormatted} fully finished, "
          "but ${thing.nameFormatted} now repeats forever, so ${dependant.nameFormatted} can never start.",
  ];
}

/// [needs] with the Needs of [add] and without those of [remove].
///
/// Each Need to add is a Need id or exact name of [group]: like the app's editor, the CLI offers only the Needs that the
/// Thing's group defines. Each Need to remove matches the value that the Thing stores first, so a Need that the group no
/// longer defines can still be removed; a Need that the Thing does not have fails.
Set<String> needsWithChanges(GroupFS group, Set<String> needs, {List<String> add = const <String>[], List<String> remove = const <String>[]}) {
  final Set<String> result = <String>{...needs, ...add.map((String reference) => needIdOf(group, reference))};
  for (final String reference in remove) {
    final String id = needs.contains(reference) ? reference : needIdOf(group, reference);
    if (!result.remove(id)) {
      throw CliException(ErrorCode.needNotFound, "The Thing has no Need \"$reference\". `things show` lists its Needs.");
    }
  }
  return result;
}

/// The id of the Need [reference] (an id, or an exact name) of [group]. A name that more than one Need shares is never guessed.
String needIdOf(GroupFS group, String reference) {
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
