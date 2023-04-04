import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:things/custom_widgets/scaffold.dart';
import 'package:things/feature/dependency/model/dependency_fs.dart';
import 'package:things/feature/user/logged_user_provider.dart';
import 'package:things/feature/thing/model/thing_fs.dart';
import 'package:things/l10n/wrapper.dart';
import 'package:things/utils/debug.dart';
import 'package:things/utils/extensions/string.dart';
import 'package:things/feature/dependency/dependencies_field.dart';
import 'package:things/feature/duration/duration_field.dart';
import 'package:things/feature/priority/priority_field.dart';
import 'package:things/widgets/gap.dart';
import 'package:things/widgets/text_form_field_custom.dart';

@RoutePage()
class ThingDetailsScreen extends StatefulWidget {
  const ThingDetailsScreen({this.thingOriginal, @PathParam("id") required this.thingId, required this.dependenciesBidirectionalOriginal, Key? key}) : super(key: key); // TODO: Pass the dependencies from a stream

  final ThingFS? thingOriginal;
  final Set<DependencyFS> dependenciesBidirectionalOriginal;
  final String? thingId;

  @override
  State<ThingDetailsScreen> createState() => _ThingDetailsScreenState();
}

class _ThingDetailsScreenState extends State<ThingDetailsScreen> {
  late final bool isThingCreation;
  late final ThingFS thing;

  //ALL THE VALUES OF THE THING THAT WILL BE EDITED AND LATER, SAVED:
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  late List<DependencyFS> requiredDependencies; // Things this thing *requires* (depends) upon to be able to be completed (other thing is required)
  late List<DependencyFS> dependentDependencies; // Things that *depend* upon this thing to be able to be completed (this thing is required)
  late double priority;
  late Duration durationMin, durationMax;

  // late Duration durationMin, durationMax;

  @override
  void initState() {
    isThingCreation = widget.thingOriginal == null;
    thing = isThingCreation ? ThingFS(groupId: Provider.of<LoggedUserProvider>(context, listen: false).user.selectedGroup!) : widget.thingOriginal!;
    dependentDependencies = DependencyFS.getDependentDependenciesOf(dependenciesBidirectional: widget.dependenciesBidirectionalOriginal.toList(), thing: thing);
    requiredDependencies = DependencyFS.getRequiredDependenciesOf(dependenciesBidirectional: widget.dependenciesBidirectionalOriginal.toList(), thing: thing);
    Debug.log(
        "From ${widget.dependenciesBidirectionalOriginal.length} dependencies, ${dependentDependencies.length} depend on this thing and ${requiredDependencies.length} are required by this thing");
    _nameController.addListener(() => setState(() {})); // Para que el botón de guardar se actualice con cualquier actualización del controlador
    _nameController.text = thing.name ?? "";
    _descriptionController.addListener(() => setState(() {})); // Para que el botón de guardar se actualice con cualquier actualización del controlador
    _descriptionController.text = thing.description ?? "";
    priority = thing.priority;
    durationMin = thing.durationMin;
    durationMax = thing.durationMax;

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    if (Provider.of<LoggedUserProvider>(context).user.selectedGroup.isNullOrEmpty) {
      return Center(child: Text(localizedText(context).noSomethingHasBeenSelected(localizedText(context).group(1))));
    }

    return ScaffoldCustom(
      pageTitle: getTitle(isThingCreation),
      appBar: AppBar(
        title: Text(getTitle(isThingCreation)),
        actions: [
          if (!isThingCreation && Provider.of<LoggedUserProvider>(context).user.activeThing != thing.id)
            IconButton(
              icon: const Icon(Icons.delete_rounded),
              onPressed: () {
                ThingFS.delete(context, thing: widget.thingOriginal!, forceDeletedTo: true);
                context.router.pop();
              },
            ),
        ],
      ),
      floatingActionButton: Visibility(
        visible: isThingValidated(),
        child: FloatingActionButton.extended(
          onPressed: () => _saveThing().then((value) => context.router.pop()),
          tooltip: localizedText(context).saveThe(localizedText(context).thing(1)),
          label: Row(
            children: [const Icon(Icons.save_rounded), Text('  ${localizedText(context).save} ')], // Spaces for proper positioning of icon-text inside the button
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
          PriorityField(initialValue: thing.priority, onUpdate: (newValue) => setState(() => priority = newValue)),
          const Gap.vertical(),
          DurationField(
              initialValueMin: thing.durationMin, initialValueMax: thing.durationMax, onUpdate: (newValueMin, newValueMax) => setState(() => {durationMin = newValueMin, durationMax = newValueMax})),
          const Gap.vertical(),
          DependenciesField(
              fieldManages: DependencyManagement.required, originalThing: thing, originalDependencies: requiredDependencies, onUpdate: (newValue) => setState(() => requiredDependencies = newValue)),
          const Gap.vertical(),
          DependenciesField(
              fieldManages: DependencyManagement.dependents,
              originalThing: thing,
              originalDependencies: dependentDependencies,
              onUpdate: (newValue) => setState(() => dependentDependencies = newValue)),
          const Gap.vertical(),
          Visibility(
              visible: isThingValidated(),
              child: Align(
                child: ElevatedButton(onPressed: () => _saveThing().then((value) => context.router.pop()), child: Text(localizedText(context).saveThe(localizedText(context).thing(1)))),
              )),
          const Gap.vertical(),
          // const SizedBox(height: CustomTheme.standardSeparation / 2),
          // TaskPriorityConfiguration(initialValue: priority, onUpdate: (newValue) => setState(() => priority = newValue)),
          // const SizedBox(height: CustomTheme.standardSeparation / 2),
          // TaskDurationConfiguration(
          //     initialValueMin: durationMin,
          //     initialValueMax: durationMax,
          //     onSave: (min, max) => setState(() {
          //       durationMin = min;
          //       durationMax = max;
          //       print("Setting state of page details with $min and $max");
          //     })),
          // const SizedBox(height: CustomTheme.standardSeparation / 2),
          // TaskParticipantsConfiguration(
          //     taskParticipants: widget.participants, // participations.map((e) => e.userData).toSet(),
          //     onSave: (newParticipants) => setState(() {
          //       widget.participants = newParticipants
          //           .map((e) => TaskParticipation(accepted: false, task: widget.task.id, user: e.user))
          //           .toSet(); //newParticipants.map((e) => TaskUserData(userData: e, task: widget.task!)).toSet();
          //     })),
          // const SizedBox(height: CustomTheme.standardSeparation * 5), // Space underneath
        ],
      ),
    );
  }

  Future<ThingFS?> _saveThing() async {
    Debug.logDev("_saveThing start");
    ThingFS newThing = thing.copyWith(
      name: _nameController.text.trimAndSetNullIfEmpty(),
      description: _descriptionController.text.trimAndSetNullIfEmpty(),
      priority: priority,
      durationMin: durationMin,
      durationMax: durationMax,
    );
    ThingFS? savedThing = await ThingFS.save(thing: newThing, context: context);

    if (savedThing != null && savedThing.id != null) {
      updateDependenciesLocal(savedThing.id!);
    }
    List<DependencyFS> allDependencies = [...dependentDependencies, ...requiredDependencies];

    // ignore_for_file: use_build_context_synchronously
    // TODO: To avoid this issue, the popping of the page should be locked while executing this method
    if (!context.mounted) Debug.logWarning("Context is not mounted! Issues with accessing the connection provider to know how to save the dependencies might arise.");
    DependencyFS.saveMany(dependencies: allDependencies, context: context);
    DependencyFS.deleteMany(
        dependencies: widget.dependenciesBidirectionalOriginal.where((element) => !requiredDependencies.contains(element) && !dependentDependencies.contains(element)).toList(), context: context);

    Debug.logDev("_saveThing end");
    return savedThing;
  }

  isThingValidated() {
    return _nameController.text.isNotEmpty || _descriptionController.text.isNotEmpty;
  }

  void updateDependenciesLocal(String savedThingId) {
    // Required
    List<DependencyFS> toRemove = [];
    List<DependencyFS> toAdd = [];
    for (var element in requiredDependencies) {
      if (element.dependentId.isNullOrEmpty) {
        toAdd.add(element.copyWith(dependentId: savedThingId));
        toRemove.add(element);
      }
    }
    requiredDependencies.removeWhere((element) => toRemove.contains(element));
    requiredDependencies.addAll(toAdd);
    // Dependent
    toRemove = [];
    toAdd = [];
    for (var element in dependentDependencies) {
      if (element.requiredId.isNullOrEmpty) {
        toAdd.add(element.copyWith(requiredId: savedThingId));
        toRemove.add(element);
      }
    }
    dependentDependencies.removeWhere((element) => toRemove.contains(element));
    dependentDependencies.addAll(toAdd);
  }

  String getTitle(bool isThingCreation) {
    return (isThingCreation) ? localizedText(context).createNew(localizedText(context).thing(1)) : "${localizedText(context).thing(1)} ${localizedText(context).details}";
  }
}
