import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:things/custom_widgets/scaffold.dart';
import 'package:things/feature/dependency/model/dependency_fs.dart';
import 'package:things/feature/group/model/group_fs.dart';
import 'package:things/feature/user/logged_user_provider.dart';
import 'package:things/feature/thing/model/thing_fs.dart';
import 'package:things/l10n/wrapper.dart';
import 'package:things/utils/debug.dart';
import 'package:things/utils/extensions/string.dart';
import 'package:things/feature/dependency/dependencies_field.dart';
import 'package:things/feature/duration/duration_field.dart';
import 'package:things/feature/priority/priority_field.dart';
import 'package:things/utils/flutter_shortcuts.dart';
import 'package:things/widgets/gap.dart';
import 'package:things/widgets/shimmer.dart';
import 'package:things/widgets/text_form_field_custom.dart';

@RoutePage()
class ThingDetailsScreen extends StatefulWidget {
  const ThingDetailsScreen({@PathParam("id") required this.thingId, @PathParam("group") required this.groupId, this.thing, this.dependenciesBidirectional, Key? key}) : super(key: key);

  final ThingFS? thing;
  final Set<DependencyFS>? dependenciesBidirectional;
  final String? thingId;
  final String groupId;

  @override
  State<ThingDetailsScreen> createState() => _ThingDetailsScreenState();
}

class _ThingDetailsScreenState extends State<ThingDetailsScreen> {
  late final bool isThingCreation;
  ThingFS? thing;
  bool authorized = true;

  //ALL THE VALUES OF THE THING THAT WILL BE EDITED AND LATER, SAVED:
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  List<DependencyFS>? requiredDependencies; // Things this thing *requires* (depends) upon to be able to be completed (other thing is required)
  List<DependencyFS>? dependentDependencies; // Things that *depend* upon this thing to be able to be completed (this thing is required)
  double? priority;
  Duration? durationMin, durationMax;

  // late Duration durationMin, durationMax;

  @override
  void initState() {
    super.initState();

    Debug.logSuccess("Initiating thing details screen. Group id: ${widget.groupId}. Thing id: ${widget.thingId ?? "null"}");

    // Setup controllers
    _nameController.addListener(() => setState(() {})); // Para que el botón de guardar se actualice con cualquier actualización del controlador
    _descriptionController.addListener(() => setState(() {})); // Para que el botón de guardar se actualice con cualquier actualización del controlador

    // Setup relevant variables independent to the async resources
    isThingCreation = widget.thingId == null;

    GroupFS.groupsOfLoggedUserFuture().then((groups) {
      if (!groups.map((e) => e.id).contains(widget.groupId)){
        // User does not have access
        setState(() => authorized = false);
      } else {
        // Load the thing
        FlutterShortcuts.ensureResourceLoaded<ThingFS?>(
          resourceOriginal: widget.thing,
          loadFunction: () => isThingCreation ? ThingFS(groupId: widget.groupId) : ThingFS.thingFuture(thingId: widget.thingId!, groupId: widget.groupId),
          onceLoaded: (thingLoaded) {
            setState(() {
              thing = thingLoaded!;
              Debug.logSuccessDownload("Thing loaded: ${thing?.id}");
              _nameController.text = thing?.name ?? "";
              _descriptionController.text = thing?.description ?? "";
              priority = thing?.priority;
              durationMin = thing?.durationMin;
              durationMax = thing?.durationMax;
            });
          },
        ).then((value) {
          FlutterShortcuts.ensureResourceLoaded<List<DependencyFS>>(
            resourceOriginal: widget.dependenciesBidirectional?.toList(),
            loadFunction: () => DependencyFS.dependenciesOfThingFuture(thingId: thing!.id),
            onceLoaded: (dependenciesLoaded) => setState(() {
              dependentDependencies = DependencyFS.getDependentDependenciesOf(dependenciesBidirectional: dependenciesLoaded ?? [], thingId: thing!.id);
              requiredDependencies = DependencyFS.getRequiredDependenciesOf(dependenciesBidirectional: dependenciesLoaded ?? [], thingId: thing!.id);
              Debug.logSuccessDownload("Loaded dependencies. ${dependentDependencies?.length ?? -1} depend on this thing and ${requiredDependencies?.length ?? -1} are required by this thing");
            }),
          );
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {

    if (!authorized) {
      return Center(child: Text(localizedText(context).unauthorized));
    }

    return ScaffoldCustom(
      pageTitle: getTitle(isThingCreation),
      appBar: AppBar(
        title: Text(getTitle(isThingCreation)),
        actions: [
          if (thing != null && !isThingCreation && Provider.of<LoggedUserProvider>(context).user.activeThing != thing!.id)
            IconButton(
              icon: const Icon(Icons.delete_rounded),
              onPressed: () {
                ThingFS.delete(context, thing: thing!, forceDeletedTo: true);
                context.router.pop();
              },
            ),
        ],
      ),
      floatingActionButton: Visibility(
        visible: isThingValid(),
        child: FloatingActionButton.extended(
          onPressed: () => _saveThing().then((value) => context.router.pop()),
          tooltip: localizedText(context).saveThe(localizedText(context).thing(1)),
          label: Row(
            children: [const Icon(Icons.save_rounded), Text('  ${localizedText(context).save} ')], // Spaces for proper positioning of icon-text inside the button
          ),
        ),
      ),
      body: ShimmerEffect(
          enabled: thing == null,
          child: Column(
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
                originalThing: thing,
                originalDependencies: requiredDependencies ?? [],
                onUpdate: (newValue) => setState(() => requiredDependencies = newValue),
              ),
              const Gap.vertical(),
              DependenciesField(
                  fieldManages: DependencyManagement.dependents,
                  originalThing: thing,
                  originalDependencies: dependentDependencies ?? [],
                  onUpdate: (newValue) => setState(() => dependentDependencies = newValue)),
              const Gap.vertical(),
              Visibility(
                  visible: isThingValid(),
                  child: Align(
                    child: ElevatedButton(onPressed: () => _saveThing().then((value) => context.router.pop()), child: Text(localizedText(context).saveThe(localizedText(context).thing(1)))),
                  )),
              const Gap.vertical(),
            ],
          )),
    );
  }

  Future<ThingFS?> _saveThing() async {
    if (thing == null) {
      Debug.logWarning("Thing is null, can not be saved.");
      return null;
    }
    Debug.logDev("_saveThing start");
    ThingFS newThing = thing!.copyWith(
      name: _nameController.text.trimAndSetNullIfEmpty(),
      description: _descriptionController.text.trimAndSetNullIfEmpty(),
      priority: priority!,
      durationMin: durationMin!,
      durationMax: durationMax!,
    );
    ThingFS? savedThing = await ThingFS.save(thing: newThing, context: context);

    if (savedThing.id != null) {
      localUpdateOfThingIdInDependenciesAfterThingCreation(savedThing.id!);
    }
    List<DependencyFS> allDependencies = [...dependentDependencies ?? [], ...requiredDependencies ?? []];

    // ignore_for_file: use_build_context_synchronously
    // TODO: To avoid this issue, the popping of the page should be locked while executing this method
    if (!context.mounted) Debug.logWarning("Context is not mounted! Issues with accessing the connection provider to know how to save the dependencies might arise.");

    DependencyFS.saveMany(dependencies: allDependencies, context: context);
    DependencyFS.deleteMany(
      dependencies: (await DependencyFS.dependenciesOfThingFuture(thingId: thing!.id)).where((element) => !allDependencies.contains(element)).toList(),
      context: context,
    );

    Debug.logDev("_saveThing end");
    return savedThing;
  }

  String getTitle(bool isThingCreation) {
    return (isThingCreation) ? localizedText(context).createNew(localizedText(context).thing(1)) : "${localizedText(context).thing(1)} ${localizedText(context).details}";
  }

  isThingValid() {
    return _nameController.text.isNotEmpty || _descriptionController.text.isNotEmpty;
  }

  // If the dependencies are created for a new thing, they will have an empty string (or null) as the ID of the new thing.
  // After creating the thing, this dependencies should be updated to include the actual real ID of the thing (before saving them to the database).
  void localUpdateOfThingIdInDependenciesAfterThingCreation(String savedThingId) {
    List<DependencyFS> missingThingId = [];
    List<DependencyFS> updatedWithThingId = [];
    // Required dependencies
    if (requiredDependencies != null) {
      for (DependencyFS dep in requiredDependencies!) {
        if (dep.dependentId.isNullOrEmpty) {
          missingThingId.add(dep);
          updatedWithThingId.add(dep.copyWith(dependentId: savedThingId));
        }
      }
      requiredDependencies!.removeWhere((element) => missingThingId.contains(element));
      requiredDependencies!.addAll(updatedWithThingId);
    }
    if (dependentDependencies != null) {
      // Dependent dependencies
      missingThingId = [];
      updatedWithThingId = [];
      for (DependencyFS dep in dependentDependencies!) {
        if (dep.requiredId.isNullOrEmpty) {
          missingThingId.add(dep);
          updatedWithThingId.add(dep.copyWith(requiredId: savedThingId));
        }
      }
      dependentDependencies!.removeWhere((element) => missingThingId.contains(element));
      dependentDependencies!.addAll(updatedWithThingId);
    }
  }
}
