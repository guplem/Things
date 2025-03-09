import "package:flutter/material.dart";
import "package:things/global/widgets/data_widget.dart";
import "package:things/feature/dependency/data/dependency.dart";
import "package:things/feature/dependency/dependency_preview.dart";
import "package:things/feature/thing/data/thing_reference.dart";
import "package:things/feature/thing/data/thing_repository.dart";
import "package:things/feature/thing/data/thing_fs.dart";
import "package:things/feature/thing/things_selector.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/flutter_essentials/library.dart";

class DependenciesDependantEditor extends DataWidget<Map<Dependency, ThingFS>?, Map<Dependency, ThingFS>> {
  const DependenciesDependantEditor({
    required this.thingId,
    required this.groupId,
    required super.onUpdate,
    required super.initialValue,
    super.key,
  });

  final String? thingId, groupId;

  @override
  State<DependenciesDependantEditor> createState() => _DependenciesAreaState();
}

class _DependenciesAreaState extends State<DependenciesDependantEditor> {
  /// The dependants of the current thing. Key: the dependency object, Value: the dependant thing
  Map<Dependency, ThingFS>? dependants;

  @override
  void initState() {
    super.initState();
    dependants = widget.initialValue;
  }

  @override
  void didUpdateWidget(covariant DependenciesDependantEditor oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.initialValue != widget.initialValue) {
      dependants = widget.initialValue;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        TextButton.icon(
          label: Text(
            localizedText(context).setAsDependency,
            softWrap: true,
          ),
          onPressed: dependants == null || widget.thingId == null || widget.groupId == null
              ? null
              : () => DataWidget.inPopup(
                    context,
                    title: localizedText(context).selectSomething(localizedText(context).thing(2)),
                    editor: ThingsSelector(
                      thingIdsToExcludeFromResults: {widget.thingId!},
                      initialValue: dependants!.values.map((t) => t.asRef()).toSet(),
                      onUpdate: (selectedThings) => _handleSelectedDependants(selectedThings),
                    ),
                  ),
          icon: const Icon(Icons.add_circle_rounded),
        ),
        // Add note about automatic saving
        Padding(
          padding: const EdgeInsets.only(top: 4.0, bottom: 8.0),
          child: Text(
            "All changes to dependencies are saved automatically",
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontStyle: FontStyle.italic,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
        ),
        if (!(dependants != null && widget.thingId != null && widget.groupId != null))
          ShimmerEffect.lines(
            enabled: true,
            lines: 1,
            linesHeight: 50,
            randomWidth: false,
            fullyRoundedBorder: false,
          ),
        if (dependants != null && widget.thingId != null && widget.groupId != null)
          ...(dependants?.entries ?? {}).map((entry) {
            return DependencyPreview(
              completionCriteria: entry.key.completionCriteria,
              thingToDisplay: entry.value.asRef(),
              onDelete: () => _removeFromDependant(entry.value),
              onChangeCompletionCriteria: (FinishedStatus newStatus) {
                // Update the dependency object
                Dependency updatedDependency = entry.key.copyWith(completionCriteria: newStatus);

                // Update the thing in the repository
                ThingFS updatedThing = entry.value.copyWith(dependencies: entry.value.dependencies.map((d) => d == entry.key ? updatedDependency : d).toSet());
                ThingRepository().set(objects: {updatedThing}, parentDocumentIds: [updatedThing.groupId]);

                // Update our local state and notify parent
                Map<Dependency, ThingFS> newDependencies = {...dependants!};
                newDependencies.remove(entry.key);
                newDependencies[updatedDependency] = updatedThing;
                setState(() {
                  dependants = newDependencies;
                  widget.onUpdate(newDependencies);
                });
              },
            );
          }),
      ],
    );
  }

  void _handleSelectedDependants(Set<ThingRef> selectedThings) async {
    Set<ThingFS> allThings = ThingRepository().rawData;

    Set<ThingRef> removedThings = dependants!.values.map((t) => t.asRef()).toSet().difference(selectedThings);
    Set<ThingRef> addedThings = selectedThings.difference(dependants!.values.map((t) => t.asRef()).toSet());

    for (ThingRef addedThing in addedThings) {
      // Find the actual thing object
      ThingFS? addedDependantThing;
      try {
        addedDependantThing = allThings.firstWhere((thing) => thing.id == addedThing.thingId && thing.groupId == addedThing.groupId);
      } catch (e) {
        Debug.logError("Could not find added dependant thing: ${addedThing.thingId}");
        continue;
      }

      // Create a dependency where the current thing is a prerequisite for the selected thing
      Dependency newDependency = Dependency(
        thingId: widget.thingId!,
        groupId: widget.groupId!,
        completionCriteria: FinishedStatus.temporallyFinished,
      );

      // Update the thing in the repository
      await ThingRepository().set(objects: {
        addedDependantThing.copyWith(dependencies: {...addedDependantThing.dependencies, newDependency})
      }, parentDocumentIds: [
        addedDependantThing.groupId
      ]);
    }

    for (ThingRef removedThing in removedThings) {
      // Find the actual thing object
      ThingFS? removedDependantThing;
      try {
        removedDependantThing = allThings.firstWhere((thing) => thing.id == removedThing.thingId && thing.groupId == removedThing.groupId);
      } catch (e) {
        Debug.logError("Could not find removed dependant thing: ${removedThing.thingId}");
        continue;
      }

      // Remove the dependency where the current thing is a prerequisite for the selected thing
      Set<Dependency> updatedDependencies = {...removedDependantThing.dependencies};
      updatedDependencies.removeWhere((element) => element.thingId == widget.thingId && element.groupId == widget.groupId);

      // Update the thing in the repository
      await ThingRepository().set(objects: {removedDependantThing.copyWith(dependencies: updatedDependencies)}, parentDocumentIds: [removedDependantThing.groupId]);
    }

    // Update our local state and notify parent
    Map<Dependency, ThingFS> newDependencies = {
      for (ThingRef thingRef in selectedThings)
        Dependency(
          thingId: thingRef.thingId,
          groupId: thingRef.groupId,
          completionCriteria: FinishedStatus.temporallyFinished,
        ): allThings.firstWhere((t) => t.id == thingRef.thingId && t.groupId == thingRef.groupId)
    };
    setState(() {
      dependants = newDependencies;
      widget.onUpdate(newDependencies);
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

    // Remove the dependency where the current thing is a prerequisite for the selected thing
    Set<Dependency> updatedDependencies = {...removedDependantThing.dependencies};
    updatedDependencies.removeWhere((element) => element.thingId == widget.thingId && element.groupId == widget.groupId);

    // Update the thing in the repository
    await ThingRepository().set(objects: {removedDependantThing.copyWith(dependencies: updatedDependencies)}, parentDocumentIds: [removedDependantThing.groupId]);

    // Update our local state and notify parent
    Map<Dependency, ThingFS> newDependencies = {...dependants!};
    newDependencies.removeWhere((dependency, thing) => thing.id == dependant.id && thing.groupId == dependant.groupId);
    setState(() {
      dependants = newDependencies;
      widget.onUpdate(newDependencies);
    });
  }
}
