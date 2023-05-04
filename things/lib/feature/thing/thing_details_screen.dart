import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "package:provider/provider.dart";
import "package:things/custom_widgets/library.dart";
import "package:things/feature/dependency/model/dependency_fs.dart";
import "package:things/feature/user/logged_user_provider.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/feature/dependency/dependencies_field.dart";
import "package:things/feature/duration/duration_field.dart";
import "package:things/feature/priority/priority_field.dart";
import "package:things/flutter_essentials/library.dart";

@RoutePage()
class ThingDetailsScreen extends StatefulWidget {
  const ThingDetailsScreen({@PathParam("thingId") required this.thingId, @PathParam("groupId") required this.groupId, this.thing, this.dependenciesBidirectional, Key? key}) : super(key: key);

  final String groupId;
  final String thingId;
  final ThingFS? thing;
  final Set<DependencyFS>? dependenciesBidirectional;

  @override
  State<ThingDetailsScreen> createState() => _ThingDetailsScreenState();
}

class _ThingDetailsScreenState extends State<ThingDetailsScreen> {
  ThingFS? thing, lastSavedThing;
  Set<DependencyFS>? lastSavedDependenciesBidirectional;

  //ALL THE VALUES OF THE THING THAT WILL BE EDITED AND LATER, SAVED:
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  List<DependencyFS>? requiredDependencies; // Things this thing *requires* (depends) upon to be able to be completed (other thing is required)
  List<DependencyFS>? dependentDependencies; // Things that *depend* upon this thing to be able to be completed (this thing is required)
  double? priority;
  Duration? durationMin, durationMax;

  bool saving = false;

  @override
  void initState() {
    super.initState();

    // Setup controllers
    _nameController.addListener(() => setState(() {})); // Para que el botón de guardar se actualice con cualquier actualización del controlador
    _descriptionController.addListener(() => setState(() {})); // Para que el botón de guardar se actualice con cualquier actualización del controlador

    // Load resources
    FlutterShortcuts.ensureResourceLoaded<ThingFS?>(
      resourceOriginal: widget.thing,
      loadFunction: () => ThingFS.thingFuture(thingId: widget.thingId, groupId: widget.groupId),
      onceLoaded: (thingLoaded) {
        setState(() {
          thing = thingLoaded!;
          lastSavedThing = thingLoaded;
          Debug.logSuccessDownload("Thing loaded: ${thing?.id}");
          _nameController.text = thing?.name ?? "";
          _descriptionController.text = thing?.description ?? "";
          priority = thing?.priority;
          durationMin = thing?.durationMin;
          durationMax = thing?.durationMax;
        });
      },
    ).then((_) {
      FlutterShortcuts.ensureResourceLoaded<List<DependencyFS>>(
        resourceOriginal: widget.dependenciesBidirectional?.toList(),
        loadFunction: () => DependencyFS.dependenciesOfThingFuture(thingId: thing!.id),
        onceLoaded: (dependenciesLoaded) => setState(() {
          lastSavedDependenciesBidirectional = dependenciesLoaded?.toSet() ?? {};
          dependentDependencies = DependencyFS.getDependentDependenciesOf(dependenciesBidirectional: dependenciesLoaded ?? [], thingId: thing!.id);
          requiredDependencies = DependencyFS.getRequiredDependenciesOf(dependenciesBidirectional: dependenciesLoaded ?? [], thingId: thing!.id);
          Debug.logSuccessDownload("Loaded dependencies. ${dependentDependencies?.length ?? -1} depend on this thing and ${requiredDependencies?.length ?? -1} are required by this thing");
        }),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () {
        if (thing != null && thingHasBeenModified()) {
          return showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: Text(localizedText(context).saveChanges),
              content: Text(localizedText(context).saveChangesExitWarning),
              actions: [
                TextButton(
                  onPressed: () => context.router.pop(true),
                  child: Text(localizedText(context).exitWithoutSaving),
                ),
                FilledButton(
                  onPressed: () {
                    _saveThing();
                    context.router.pop(true);
                  },
                  child: Text(localizedText(context).save),
                ),
              ],
            ),
          ).then((value) => value ?? false);
        } else {
          return Future.value(true);
        }
      },
      child: ScaffoldCustom(
        pageTitle: "${localizedText(context).thing(1)} ${localizedText(context).details}",
        appBar: AppBar(
          title: Text("${localizedText(context).thing(1)} ${localizedText(context).details}"),
          actions: [
            if (thing != null && Provider.of<LoggedUserProvider>(context).user.activeThing != thing!.id)
              IconButton(
                icon: const Icon(Icons.delete_rounded),
                onPressed: () {
                  ThingFS.deleteSoft(context, thing: thing!, forceDeleted: true);
                  context.router.pop();
                },
              ),
          ],
        ),
        floatingActionButton: FloatingButtonVisibility(
          visible: canThingBeSaved() && thingHasBeenModified(),
          child: FloatingActionButton.extended(
            enableFeedback: !saving,
            onPressed: saving ? null : () => _saveThing(),
            tooltip: localizedText(context).saveThe(localizedText(context).thing(1)),
            label: Row(
              children: [
                saving ? const LoadingSpinnerIndicator(small: true) : const Icon(Icons.save_rounded),
                if (saving) const Gap.horizontal(),
                Text("  ${localizedText(context).save} ")
              ], // Spaces for proper positioning of icon-text inside the button
            ),
          ),
        ),
        body: Column(
          children: [
            const Gap.vertical(),
            TextFormFieldCustom(controller: _nameController, label: localizedText(context).name),
            const Gap.vertical(),
            TextFormFieldCustom(controller: _descriptionController, label: localizedText(context).description),
            const Gap.vertical(),
            PriorityField(initialValue: thing?.priority, onUpdate: (newValue) => setState(() => priority = newValue)),
            const Gap.vertical(),
            DurationField(
              initialValueMin: thing?.durationMin,
              initialValueMax: thing?.durationMax,
              onUpdate: (newValueMin, newValueMax) => setState(() => {durationMin = newValueMin, durationMax = newValueMax}),
            ),
            const Gap.vertical(),
            DependenciesField(
              fieldManages: DependencyManagement.required,
              thingId: thing?.id,
              groupId: thing?.groupId,
              dependencies: requiredDependencies,
              onUpdate: (newValue) => setState(() => requiredDependencies = newValue),
            ),
            const Gap.vertical(),
            DependenciesField(
                fieldManages: DependencyManagement.dependents,
                thingId: thing?.id,
                groupId: thing?.groupId,
                dependencies: dependentDependencies,
                onUpdate: (newValue) => setState(() => dependentDependencies = newValue)),
            const Gap.vertical(),
            Align(
              child: FilledButton(
                onPressed: saving || !canThingBeSaved() || !thingHasBeenModified() ? null : () => _saveThing(),
                child: Text(localizedText(context).saveThe(localizedText(context).thing(1))),
              ),
            ),
            const Gap.vertical(),
          ],
        ),
      ),
    );
  }

  Future<void> _saveThing() async {
    if (!canThingBeSaved()) {
      Debug.logWarning("Thing data is invalid, can not be saved.");
      return;
    }
    if (!thingHasBeenModified()) {
      Debug.logWarning("Thing has not been modified, can not be saved.");
      return;
    }
    setState(() {
      saving = true;
    });

    ThingFS newThing = getUpdatedThing()!;
    ThingFS.overrideData(thing: newThing, context: context);

    List<DependencyFS> allDependenciesBidirectional = [...dependentDependencies ?? [], ...requiredDependencies ?? []];
    List<DependencyFS> dependenciesInDatabase = await DependencyFS.dependenciesOfThingFuture(thingId: thing!.id);
    List<DependencyFS> removedDependencies = dependenciesInDatabase.where((element) => !allDependenciesBidirectional.contains(element)).toList();

    Debug.logDev("Total amount of dependencies = ${allDependenciesBidirectional.length}");
    Debug.logDev("Dependencies to remove = ${removedDependencies.length}");

    DependencyFS.overrideMany(dependencies: allDependenciesBidirectional, context: context);
    DependencyFS.deleteMany(dependencies: removedDependencies, context: context);

    setState(() {
      saving = false;
      lastSavedThing = newThing;
      lastSavedDependenciesBidirectional = allDependenciesBidirectional.toSet();
    });
  }

  ThingFS? getUpdatedThing() {
    if (thing == null) return null;

    return thing!.copyWith(
      name: _nameController.text.trimAndSetNullIfEmpty(),
      description: _descriptionController.text.trimAndSetNullIfEmpty(),
      priority: priority!,
      durationMin: durationMin!,
      durationMax: durationMax!,
    );
  }

  /// Checks if a base thing exists and if the data to be saved is valid
  bool canThingBeSaved() {
    return thing != null && (_nameController.text.isNotEmpty || _descriptionController.text.isNotEmpty);
  }

  bool thingHasBeenModified() {
    // This condition won't work perfectly if the user is accessing the screen using only the group/thing ids (without a ThingFS object).
    // If so, it will be interpreted as the thing having modifications, even if the user didn't change anything.
    ThingFS? newThing = getUpdatedThing();
    if (newThing == null) return false;

    List<DependencyFS> finalDependenciesBidirectional = [...dependentDependencies ?? [], ...requiredDependencies ?? []];

    bool dependenciesHaveBeenModified = (lastSavedDependenciesBidirectional == null) ||
        (finalDependenciesBidirectional.length != lastSavedDependenciesBidirectional?.length) ||
        (finalDependenciesBidirectional.any((dep) => !lastSavedDependenciesBidirectional!.contains(dep))) ||
        (lastSavedDependenciesBidirectional!.any((dep) => !finalDependenciesBidirectional.contains(dep)));

    return lastSavedThing != newThing || dependenciesHaveBeenModified;
  }
}
