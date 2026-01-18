import "package:flutter/material.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/global/widgets/data_widget.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/module/dependency/data/dependency.dart";
import "package:things/module/dependency/dependency_preview.dart";
import "package:things/module/thing/data/thing_fs.dart";
import "package:things/module/thing/data/thing_reference.dart";
import "package:things/module/thing/data/thing_repository.dart";
import "package:things/module/thing/things_selector.dart";
import "package:things/theme/app_icons.dart";

/// Editor for managing which things depend on the current thing (dependants).
///
/// This editor saves changes directly to the database (unlike other editors that wait for a page save).
/// Each Dependency includes a `dependantThingId` field to ensure uniqueness in Map keys.
class DependenciesDependantEditor extends DataWidget<Map<Dependency, ThingFS>?, Map<Dependency, ThingFS>> {
  const DependenciesDependantEditor({required this.thingId, required this.groupId, required super.onUpdate, required super.initialValue, super.key});

  final String? thingId, groupId;

  @override
  State<DependenciesDependantEditor> createState() => _DependenciesAreaState();
}

class _DependenciesAreaState extends State<DependenciesDependantEditor> {
  /// The dependants of the current thing.
  /// Key: Dependency object.
  /// Value: The dependant ThingFS.
  Map<Dependency, ThingFS>? dependants;

  @override
  void initState() {
    super.initState();
    dependants = widget.initialValue != null ? Map<Dependency, ThingFS>.from(widget.initialValue!) : null;
  }

  // This should be the only "editor" of a Thing's field that doesn't have a user-edit flag
  // because the Thing does not hold the other Thing's dependencies and the changes are automatically saved
  @override
  void didUpdateWidget(covariant DependenciesDependantEditor oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.initialValue != widget.initialValue) {
      dependants = widget.initialValue != null ? Map<Dependency, ThingFS>.from(widget.initialValue!) : null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        // Button to open the dependants selector popup
        TextButton.icon(
          label: Text(localizedText(context).setAsDependency, softWrap: true),
          onPressed: dependants == null || widget.thingId == null || widget.groupId == null
              ? null
              : () => DataWidget.inPopup(
                  context,
                  title: localizedText(context).selectSomething(localizedText(context).thing(2)),
                  editor: (BuildContext dialogContext) => ThingsSelector(
                    // Don't allow selecting the current thing as its own dependant
                    thingIdsToExcludeFromResults: {widget.thingId!},
                    // Show currently selected dependant things
                    initialValue: dependants!.values.map((t) => t.asRef()).toSet(),
                    onUpdate: (selectedThings) => _handleSelectedDependants(selectedThings),
                  ),
                ),
          icon: const Icon(AppIcons.addCircle),
        ),
        // Loading shimmer while data is not available
        if (!(dependants != null && widget.thingId != null && widget.groupId != null))
          ShimmerEffect.lines(enabled: true, lines: 1, linesHeight: 50, randomWidth: false, fullyRoundedBorder: false),
        // Display each dependant thing with its dependency settings
        if (dependants != null && widget.thingId != null && widget.groupId != null)
          ...(dependants!.entries).map((entry) {
            return DependencyPreview(
              completionCriteria: entry.key.completionCriteria,
              thingToDisplay: entry.value.asRef(),
              onDelete: () => _removeFromDependant(entry.value),
              onChangeCompletionCriteria: (FinishedStatus newStatus) async {
                // Create updated dependency with new completion criteria (preserving dependantThingId)
                Dependency updatedDependency = entry.key.copyWith(completionCriteria: newStatus);

                // Update the dependant thing's dependencies set
                Set<Dependency> updatedDependantDependencies = entry.value.dependencies.map((Dependency d) {
                  if (d.thingId == widget.thingId && d.groupId == widget.groupId) {
                    return d.copyWith(completionCriteria: newStatus);
                  }
                  return d;
                }).toSet();

                // Save to database
                await ThingRepository().dependenciesChange(thingReference: entry.value.asRef(), dependencies: updatedDependantDependencies);
                registerDependantsUpdate();

                // Update local state
                ThingFS updatedDependantThing = entry.value.copyWith(dependencies: updatedDependantDependencies);
                Map<Dependency, ThingFS> newDependants = Map<Dependency, ThingFS>.from(dependants!);
                newDependants.remove(entry.key);
                newDependants[updatedDependency] = updatedDependantThing;

                setState(() {
                  dependants = newDependants;
                  widget.onUpdate(newDependants);
                });
              },
            );
          }),
        Gap.vertical(),
        Text(
          localizedText(context).allChangesSavedAutomatically,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic, color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
      ],
    );
  }

  void _handleSelectedDependants(Set<ThingRef> selectedThings) async {
    Set<ThingFS> allThings = ThingRepository().rawData;

    // Calculate what was added and removed
    Set<ThingRef> currentDependantRefs = dependants!.values.map((t) => t.asRef()).toSet();
    Set<ThingRef> removedThings = currentDependantRefs.difference(selectedThings);
    Set<ThingRef> addedThings = selectedThings.difference(currentDependantRefs);

    // Handle additions
    for (ThingRef addedThingRef in addedThings) {
      ThingFS? addedDependantThing;
      try {
        addedDependantThing = allThings.firstWhere((thing) => thing.id == addedThingRef.thingId && thing.groupId == addedThingRef.groupId);
      } catch (e) {
        Debug.logError("Could not find added dependant thing: ${addedThingRef.thingId}");
        continue;
      }

      // Create dependency with dependantThingId for uniqueness
      Dependency newDependency = Dependency(
        thingId: widget.thingId!,
        groupId: widget.groupId!,
        completionCriteria: FinishedStatus.temporallyFinished,
        dependantThingId: addedDependantThing.id,
      );

      // Update the dependant thing's dependencies and save
      Set<Dependency> updatedDependencies = {...addedDependantThing.dependencies, newDependency};
      await ThingRepository().dependenciesChange(thingReference: addedDependantThing.asRef(), dependencies: updatedDependencies);
    }

    // Handle removals
    for (ThingRef removedThingRef in removedThings) {
      ThingFS? removedDependantThing;
      try {
        removedDependantThing = allThings.firstWhere((thing) => thing.id == removedThingRef.thingId && thing.groupId == removedThingRef.groupId);
      } catch (e) {
        Debug.logError("Could not find removed dependant thing: ${removedThingRef.thingId}");
        continue;
      }

      // Remove the dependency pointing to the current thing
      Set<Dependency> updatedDependencies = {...removedDependantThing.dependencies};
      updatedDependencies.removeWhere((element) => element.thingId == widget.thingId && element.groupId == widget.groupId);
      // Update the Thing in the repository
      await ThingRepository().dependenciesChange(thingReference: removedDependantThing.asRef(), dependencies: updatedDependencies);
    }

    registerDependantsUpdate();

    // Build new local state from the selected things
    Map<Dependency, ThingFS> newDependants = {};
    for (ThingRef thingRef in selectedThings) {
      ThingFS? thing;
      try {
        thing = allThings.firstWhere((t) => t.id == thingRef.thingId && t.groupId == thingRef.groupId);
      } catch (e) {
        continue;
      }

      // Create dependency with dependantThingId for uniqueness
      Dependency dependency = Dependency(
        thingId: widget.thingId!,
        groupId: widget.groupId!,
        completionCriteria: FinishedStatus.temporallyFinished,
        dependantThingId: thing.id,
      );
      newDependants[dependency] = thing;
    }

    setState(() {
      dependants = newDependants;
      widget.onUpdate(newDependants);
    });
  }

  void _removeFromDependant(ThingFS dependant) async {
    // Find the actual thing object
    ThingFS? removedDependantThing;
    try {
      removedDependantThing = ThingRepository().rawData.firstWhere((thing) => thing.id == dependant.id && thing.groupId == dependant.groupId);
    } catch (e) {
      Debug.logError("Could not find removed dependant thing: ${dependant.id}");
      return;
    }

    // Remove the dependency pointing to the current thing
    Set<Dependency> updatedDependencies = {...removedDependantThing.dependencies};
    updatedDependencies.removeWhere((element) => element.thingId == widget.thingId && element.groupId == widget.groupId);

    // Update the thing in the repository
    await ThingRepository().dependenciesChange(thingReference: removedDependantThing.asRef(), dependencies: updatedDependencies);
    registerDependantsUpdate();

    // Update local state
    Map<Dependency, ThingFS> newDependants = Map<Dependency, ThingFS>.from(dependants!);
    newDependants.removeWhere((dependency, thing) => thing.id == dependant.id && thing.groupId == dependant.groupId);

    setState(() {
      dependants = newDependants;
      widget.onUpdate(newDependants);
    });
  }

  void registerDependantsUpdate() {
    // Notify the repository that the dependants of the current thing have changed.
    if (widget.thingId != null && widget.groupId != null) {
      ThingRepository().dependantsUpdate(
        thingReference: ThingRef(thingId: widget.thingId!, groupId: widget.groupId!),
      );
    }
  }
}
