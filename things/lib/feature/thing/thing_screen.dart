import "package:auto_route/auto_route.dart";
import "package:flutter/foundation.dart";
import "package:flutter/material.dart";
import "package:flutter_heatmap_calendar/flutter_heatmap_calendar.dart";
import "package:intl/intl.dart";
import "package:things/custom_widgets/library.dart";
import "package:things/feature/completion/completion_editor.dart";
import "package:things/feature/completion/completion_helper.dart";
import "package:things/feature/dependency/data/dependency_fs.dart";
import "package:things/feature/dependency/data/dependency_repository.dart";
import "package:things/feature/dependency/dependencies_editor.dart";
import "package:things/feature/duration/duration_editor.dart";
import "package:things/feature/frequency/frequency_data.dart";
import "package:things/feature/frequency/frequency_editor.dart";
import "package:things/feature/group/data/group_fs.dart";
import "package:things/feature/group/group_selector.dart";
import "package:things/feature/importance/importance_editor.dart";
import "package:things/feature/need/needs_editor.dart";
import "package:things/feature/schedule/schedule_data.dart";
import "package:things/feature/schedule/schedule_editor.dart";
import "package:things/feature/thing/data/thing_fs.dart";
import "package:things/feature/thing/data/thing_reference.dart";
import "package:things/feature/thing/data/thing_repository.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/router/app_router.dart";
import "package:things/router/app_router.gr.dart";
import "package:things/theme/theme_custom.dart";

@RoutePage()
class ThingScreen extends StatefulWidget {
  const ThingScreen({@PathParam("thingId") required this.thingId, @PathParam("groupId") required this.groupId, this.dependenciesBidirectional, super.key});

  final String groupId;
  final String thingId;
  final Set<DependencyFS>? dependenciesBidirectional;

  @override
  State<ThingScreen> createState() => _ThingScreenState();
}

class _ThingScreenState extends State<ThingScreen> {
  // WHAT IS CURRENTLY STORED IN THE DATABASE (theoretically)
  Set<DependencyFS>? savedDependenciesBidirectional;

  //ALL THE VALUES OF THE THING THAT WILL BE EDITED AND LATER, SAVED:
  String? name;
  String? description;
  Set<DependencyFS>? requiredDependencies; // Things this thing *requires* (depends) upon to be able to be completed (other thing is required)
  Set<DependencyFS>? dependentDependencies; // Things that *depend* upon this thing to be able to be completed (this thing is required)
  double? importance;
  Set<String>? needs;
  Duration? durationMin, durationMax;
  DateTime? startDate, endDate;
  WeeklySchedule? weeklySchedule;
  FrequencyData? frequency;
  List<DateTime>? completionDates;

  // PAGE CONFIGURATION VARIABLES
  bool saving = false;

  @override
  void initState() {
    super.initState();

    ThingRef thingRef = ThingRef(groupId: widget.groupId, thingId: widget.thingId);

    // Load resources
    FlutterShortcuts.ensureResourceLoaded<Set<DependencyFS>>(
      resourceOriginal: widget.dependenciesBidirectional?.toSet(),
      loadFunction: DependencyRepository().dependenciesOfThing(thingRef: thingRef).future,
      onceLoaded: (dependenciesLoaded) => setState(() {
        savedDependenciesBidirectional = dependenciesLoaded ?? {};
        dependentDependencies = DependencyRepository().getDependentDependenciesOf(dependenciesBidirectional: dependenciesLoaded ?? {}, thingId: widget.thingId);
        requiredDependencies = DependencyRepository().getRequiredDependenciesOf(dependenciesBidirectional: dependenciesLoaded ?? {}, thingId: widget.thingId);
        Debug.logDownloaded("Loaded dependencies. ${dependentDependencies?.length ?? -1} depend on this thing and ${requiredDependencies?.length ?? -1} are required by this thing");
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThingFS?>(
        valueListenable: ThingRepository().dataNotifiersOf([widget.thingId]).first,
        builder: (BuildContext context, ThingFS? savedThing, Widget? child) {
          return SaveBeforeExitWarning(
            showWarning: _hasModifications(savedThing) && !saving,
            allowSave: _allowSave(savedThing),
            onSave: _save,
            currentRouteName: ThingRoute.name,
            scaffold: ScaffoldCustom.scrollable(
              pageTitle: "${localizedText(context).thing(1)} ${localizedText(context).details}",
              appBar: AppBar(
                title: Text("${localizedText(context).thing(1)} ${localizedText(context).details}"),
                actions: [
                  if (savedThing?.id != null)
                    IconButton(
                      tooltip: localizedText(context).switchGroup,
                      icon: const Icon(Icons.change_circle_rounded),
                      onPressed: _hasModifications(savedThing)
                          ? null
                          : () {
                              // Open popup to select a new group
                              DataWidget.inPopup(
                                context,
                                title: localizedText(context).selectTheMasc(localizedText(context).group(1)),
                                editor: GroupSelector(
                                  initialValue: savedThing!.groupId,
                                  excludeFromResults: {savedThing.groupId},
                                  onUpdate: (GroupFS newGroup) async {
                                    AppRouter().maybePop();
                                    if (newGroup.id == null) return;

                                    ThingFS thingInNewGroup = (await ((await ThingRepository().set(objects: {savedThing.copyWith(id: null, groupId: newGroup.id!)}, parentDocumentIds: [newGroup.id!])).future())).first;
                                    if (thingInNewGroup.id == null) return;

                                    ThingRepository().deleteHard(parentDocumentIds: [savedThing.groupId], documentIds: {savedThing.id!});

                                    // Dependencies
                                    Set<DependencyFS> allDependenciesRelatedToThisThing = {...?savedDependenciesBidirectional};
                                    Set<DependencyFS> updatedDependencies = {};
                                    for (DependencyFS dep in allDependenciesRelatedToThisThing) {
                                      if (dep.required.thingId == savedThing.id) {
                                        updatedDependencies.add(dep.copyWith(
                                          required: dep.required.copyWith(groupId: newGroup.id!, thingId: thingInNewGroup.id!),
                                        ));
                                      } else if (dep.dependent.thingId == savedThing.id) {
                                        updatedDependencies.add(dep.copyWith(
                                          dependent: dep.dependent.copyWith(groupId: newGroup.id!, thingId: thingInNewGroup.id!),
                                        ));
                                      }
                                    }
                                    DependencyRepository().set(objects: updatedDependencies);

                                    // Replace Route
                                    AppRouter().maybePop();
                                  },
                                ),
                              );
                            },
                    ),
                  if (savedThing != null)
                    IconButton(
                      tooltip: localizedText(context).delete,
                      icon: const Icon(Icons.delete_rounded),
                      onPressed: () {
                        showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: Text(localizedText(context).warning),
                            content: Text(localizedText(context).deleteWarning(savedThing.nameFormatted)),
                            actions: [
                              TextButton(
                                onPressed: () => AppRouter().maybePop(),
                                child: Text(localizedText(context).cancel),
                              ),
                              FilledButton(
                                onPressed: () {
                                  if ((savedDependenciesBidirectional ?? {}).isNotEmpty) {
                                    showDialog(
                                        context: context,
                                        builder: (context) => AlertDialog(
                                              title: Text(localizedText(context).warning),
                                              content: Text(localizedText(context).dependenciesAndRequirementsWillBeDeleted),
                                              actions: [
                                                FilledButton(
                                                  onPressed: () => AppRouter().maybePop(),
                                                  child: Text(localizedText(context).cancel),
                                                ),
                                                TextButton(
                                                  onPressed: () => _delete(savedThing),
                                                  child: Text(localizedText(context).understood),
                                                ),
                                              ],
                                            ));
                                  } else {
                                    _delete(savedThing);
                                  }
                                },
                                child: Text(localizedText(context).delete),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                ],
              ),
              floatingActionButton: FloatingButtonVisibility(
                visible: _allowSave(savedThing),
                child: FloatingActionButton.extended(
                  enableFeedback: !saving,
                  onPressed: saving ? null : () => _save(savedThing).then((_) => AppRouter().maybePopOnNextFrame()),
                  tooltip: localizedText(context).saveTheFem(localizedText(context).thing(1)),
                  label: Row(
                    children: [const Icon(Icons.save_rounded), Text("  ${localizedText(context).save} ")], // Spaces for proper positioning of icon-text inside the button
                  ),
                ),
              ),
              bodyBuilder: (BuildContext context, ScrollController scrollController) {
                return SingleChildScrollView(
                  controller: scrollController,
                  child: SmartPaddingCenterColumn(
                    child: savedThing?.deletionDate != null
                        ? Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Text(localizedText(context).thisHasBeenDeleted(localizedText(context).thing(1).toLowerCase())),
                              const Gap.verticalNewSection(),
                              FilledButton.tonalIcon(
                                icon: const Icon(Icons.navigate_next_rounded),
                                label: Text(localizedText(context).restore),
                                onPressed: () => AppRouter().replace(TrashRoute(selectedGroupId: savedThing!.groupId)),
                              )
                            ],
                          )
                        : Column(
                            children: [
                              if (kDebugMode && savedThing != null) Text(savedThing.readyToDo() ? "This is NOT blocked" : "This is blocked"),
                              const Gap.vertical(),
                              Hero(
                                tag: "thing-${widget.thingId}",
                                child: DataWidget.inCard(
                                  title: null,
                                  editor: TextFormFieldCustom(
                                    initialValue: savedThing?.name,
                                    onUpdate: (text) => setState(() => name = text),
                                    label: localizedText(context).name,
                                  ),
                                ),
                              ),
                              const Gap.vertical(),
                              DataWidget.inCard(
                                title: null,
                                editor: TextFormFieldCustom(
                                  initialValue: savedThing?.description,
                                  onUpdate: (text) {
                                    setState(() => description = text);
                                    Debug.logDev("Description updated to: $text, Has modifications: ${_hasModifications(savedThing)}");
                                  },
                                  label: localizedText(context).description,
                                ),
                              ),
                              const Gap.vertical(),
                              DataWidget.inCard(
                                title: localizedText(context).duration,
                                center: true,
                                editor: DurationEditor(
                                  emptySelectionAllowed: true,
                                  initialValue: savedThing?.expectedDuration,
                                  onUpdate: (newValue) => setState(() {
                                    durationMin = newValue?.min;
                                    durationMax = newValue?.max;
                                  }),
                                ),
                              ),
                              const Gap.vertical(),
                              DataWidget.inCard(
                                title: localizedText(context).importance(1),
                                editor: ImportanceEditor(initialValue: savedThing?.importance, onUpdate: (newValue) => setState(() => importance = newValue)),
                              ),
                              const Gap.vertical(),
                              DataWidget.inCard(
                                title: localizedText(context).need(2),
                                helpMessage: localizedText(context).needsLongDescription,
                                editor: NeedsEditor(
                                  initialValue: savedThing?.needs,
                                  onUpdate: (newValue) => setState(() => needs = newValue),
                                ),
                              ),
                              const Gap.vertical(),
                              DataWidget.inCard(
                                title: localizedText(context).frequency,
                                helpMessage: localizedText(context).frequencyDescription,
                                center: true,
                                editor: FrequencyEditor(
                                  initialValue: savedThing == null ? null : FrequencyData.fromThing(savedThing),
                                  onUpdate: (newValue) => setState(() => frequency = newValue),
                                ),
                              ),
                              const Gap.vertical(),
                              DataWidget.inCard(
                                title: localizedText(context).scheduleThing,
                                helpMessage: localizedText(context).scheduleThingDescription,
                                editor: ScheduleEditor(
                                  initialValue: savedThing == null ? null : ScheduleData.fromThing(savedThing),
                                  onUpdate: (newValue) => setState(() {
                                    startDate = newValue.start;
                                    weeklySchedule = newValue.weeklySchedule.isNullOrEmpty ? null : newValue.weeklySchedule.copy();
                                  }),
                                ),
                              ),
                              const Gap.vertical(),
                              DataWidget.inCard(
                                  title: localizedText(context).requiredThings,
                                  editor: DependenciesEditor(
                                    manages: DependencyManagement.required,
                                    thingId: savedThing?.id,
                                    groupId: savedThing?.groupId,
                                    initialValue: requiredDependencies,
                                    onUpdate: (newValue) {
                                      setState(() => requiredDependencies = newValue);
                                      if (savedThing != null) updateHasCircularDependencies(savedThing);
                                    },
                                  )),
                              const Gap.vertical(),
                              DataWidget.inCard(
                                  title: localizedText(context).dependantThings,
                                  editor: DependenciesEditor(
                                      manages: DependencyManagement.dependents,
                                      thingId: savedThing?.id,
                                      groupId: savedThing?.groupId,
                                      initialValue: dependentDependencies,
                                      onUpdate: (newValue) {
                                        setState(() => dependentDependencies = newValue);
                                        if (savedThing != null) updateHasCircularDependencies(savedThing);
                                      })),
                              const Gap.vertical(),
                              AreaCard(
                                child: Padding(
                                  padding: ThemeCustom.paddingInnerCard,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    children: [
                                      TitleOfCard(title: localizedText(context).completionDates, padding: false),
                                      Center(
                                          child: HeatMap(
                                        colorsets: {0: ThemeCustom.colorScheme(context).primaryContainer},
                                        datasets: getCompletionTimesPerDay(completionDates),
                                        startDate: completionDates?.firstOrNull,
                                        endDate: DateTime.now(),
                                        defaultColor: Colors.transparent,
                                        //ThemeCustom.colorScheme(context).surfaceVariant,
                                        colorMode: ColorMode.opacity,
                                        textColor: ThemeCustom.colorScheme(context).onSurface,
                                        // textColor: ThemeCustom.colorScheme(context).onPrimary,
                                        borderRadius: ThemeCustom.borderRadiusStandardValue,
                                        scrollable: true,
                                        showText: true,
                                        showColorTip: false,
                                        onClick: savedThing == null
                                            ? null
                                            : (DateTime selectedDate) {
                                                DataWidget.inPopup(context,
                                                    title: localizedText(context).completionsOf(DateFormat.yMMMMd().format(selectedDate)),
                                                    editor: CompletionEditor(
                                                      selectedDate: selectedDate,
                                                      initialValue: completionDates?.where((DateTime element) => element.isSameDay(selectedDate)).toList(),
                                                      onUpdate: (List<DateTime> newValue) => setState(() {
                                                        completionDates?.removeWhere((element) => element.isSameDay(selectedDate));
                                                        completionDates?.addAll(newValue);
                                                        completionDates?.sort();
                                                      }),
                                                    ));
                                              },
                                      )),
                                    ],
                                  ),
                                ),
                              ),
                              const Gap.vertical(),
                              Align(
                                child: FilledButton(
                                  onPressed: saving || !_allowSave(savedThing) ? null : () => _save(savedThing).then((_) => AppRouter().maybePopOnNextFrame()),
                                  child: Text(localizedText(context).saveTheFem(localizedText(context).thing(1))),
                                ),
                              ),
                              const Gap.vertical(),
                            ],
                          ),
                  ),
                );
              },
            ),
          );
        });
  }

// ----------------------------------- //
// -------------- LOGIC -------------- //
// ----------------------------------- //

  /// Returns a thing with all the modifications applied to it
  ThingFS _getUpdated(ThingFS savedThing) {
    return savedThing.copyWith(
      name: name,
      description: description,
      importance: importance,
      needs: needs,
      durationMin: durationMin,
      durationMax: durationMax,
      startDate: startDate,
      finishDate: frequency?.finishDate,
      weeklySchedule: weeklySchedule,
      repetitions: frequency?.repetitions,
      repetitionsUnit: frequency?.repetitionsUnit,
      wait: frequency?.wait,
      waitUnit: frequency?.waitUnit,
      completionDates: completionDates,
    );
  }

  /// Check if anything has been modified since the last save
  bool _hasModifications(ThingFS? savedThing) {
    if (savedThing == null) return false;
    // This condition won't work perfectly if the user is accessing the screen using only the group/thing ids (without a ThingFS object).
    // If so, it will be interpreted as the thing having modifications, even if the user didn't change anything.
    ThingFS newThing = _getUpdated(savedThing);
    if (newThing == savedThing) return false;

    List<DependencyFS> finalDependenciesBidirectional = [...dependentDependencies ?? [], ...requiredDependencies ?? []];

    bool dependenciesHaveBeenModified = savedDependenciesBidirectional == null
        ? false
        : (finalDependenciesBidirectional.length != savedDependenciesBidirectional?.length) || (finalDependenciesBidirectional.any((dep) => !savedDependenciesBidirectional!.contains(dep))) || (savedDependenciesBidirectional!.any((dep) => !finalDependenciesBidirectional.contains(dep)));

    return dependenciesHaveBeenModified;
  }

  /// Mostly used to enable the click on "save buttons", for example, to determining if the floating action button (FAB) should be visible or not
  bool _allowSave(ThingFS? savedThing) => savedThing != null && _hasModifications(savedThing) && _getUpdated(savedThing).isValid;

  /// Saves the thing with the modifications to the database
  Future<void> _save(ThingFS? savedThing) async {
    Debug.logWarningIf(!(canBeSaved(savedThing)), "Thing data is invalid, can not be saved.");
    Debug.logWarningIf(hasCircularDependencies, "Thing has a circular dependency.");

    if (savedThing == null) {
      Debug.logError("Trying to update a thing that is null, this probably means that no check for allowed saving was done");
      return;
    }
    Debug.logWarningIf(!_allowSave(savedThing), "Trying to save a thing not allowed to be saved");

    setState(() => saving = true);

    ThingFS newThing = _getUpdated(savedThing);
    if (newThing != savedThing) ThingRepository().set(objects: {newThing}, parentDocumentIds: [newThing.groupId]);

    Set<DependencyFS> allDependenciesBidirectional = {...dependentDependencies ?? [], ...requiredDependencies ?? []};
    Set<DependencyFS> dependenciesInDatabase = await DependencyRepository().dependenciesOfThing(thingRef: savedThing.asRef()).future<DependencyFS>();
    Set<DependencyFS> removedDependencies = dependenciesInDatabase.where((element) => !allDependenciesBidirectional.contains(element)).toSet();

    if (allDependenciesBidirectional.any((dep) => !savedDependenciesBidirectional!.contains(dep))) {
      DependencyRepository().set(objects: allDependenciesBidirectional);
    }
    DependencyRepository().deleteHard(documentIds: removedDependencies.map((e) => e.id!).toSet());

    setState(() {
      saving = false;
      savedThing = newThing;
      savedDependenciesBidirectional = allDependenciesBidirectional.toSet();
    });
  }

  bool hasCircularDependencies = false;

  Future<bool> _checkAreDependenciesCircular(ThingFS savedThing) async {
    // Used to avoid having to fetch multiple times the same data from the database
    Set<ThingRef> alreadyScanned = {};

    Future<bool?> recursiveCheck({required Set<DependencyFS> dependencies}) async {
      for (DependencyFS dep in dependencies) {
        if (dep.required.thingId == savedThing.id) return true;
        if (alreadyScanned.contains(dep.required)) continue; // Avoids fetching the same data multiple times from the database
        alreadyScanned.add(dep.required);
        bool? ret = await recursiveCheck(dependencies: await DependencyRepository().dependenciesOfThing(thingRef: dep.required).future<DependencyFS>());
        if (ret != null) return ret;
      }
      return null;
    }

    bool? ret = await recursiveCheck(dependencies: requiredDependencies ?? {});
    if (ret != null) return ret;

    // No circular dependencies found
    return false;
  }

  Future<bool> updateHasCircularDependencies(ThingFS savedThing) async {
    setState(() => this.hasCircularDependencies = true); // To ensure no option to save the Thing before the check is completed
    bool hasCircularDependencies = await _checkAreDependenciesCircular(savedThing);
    setState(() => this.hasCircularDependencies = hasCircularDependencies);
    if (hasCircularDependencies) {
      // Show alert dialog alerting of the issue
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(localizedText(context).warning),
          content: Text(localizedText(context).circularDependenciesHaveBeenCreated),
          actions: [
            TextButton(
              onPressed: () => AppRouter().maybePop(),
              child: Text(localizedText(context).accept),
            ),
          ],
        ),
      );
    }
    return hasCircularDependencies;
  }

  /// Validation, Checks if a base thing exists and if the data to be saved is valid
  bool canBeSaved(ThingFS? savedThing) {
    return savedThing != null && savedDependenciesBidirectional != null && (!name.isNullOrEmpty || !description.isNullOrEmpty) && !hasCircularDependencies;
  }

  /// Soft deletes the thing and pops the page
  void _delete(ThingFS savedThing) {
    ThingRepository().deleteSoftSwitch(thing: savedThing, forceDeleted: true);
    AppRouter().popUntilPoppedRouteWithName(ThingRoute.name);
  }
}
