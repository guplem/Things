import "package:auto_route/auto_route.dart";
import "package:flutter/foundation.dart";
import "package:flutter/material.dart";
import "package:flutter_heatmap_calendar/flutter_heatmap_calendar.dart";
import "package:intl/intl.dart";
import "package:things/global/widgets/library.dart";
import "package:things/feature/completion/completion_editor.dart";
import "package:things/feature/completion/completion_helper.dart";
import "package:things/feature/dependency/data/dependency.dart";
import "package:things/feature/dependency/dependencies_dependant_editor.dart";
import "package:things/feature/dependency/dependencies_required_editor.dart";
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
import "package:things/feature/thing/data/thing_repository.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/router/app_router.dart";
import "package:things/router/app_router.gr.dart";
import "package:things/theme/theme_custom.dart";

@RoutePage()
class ThingScreen extends StatefulWidget {
  const ThingScreen({@PathParam("thingId") required this.thingId, @PathParam("groupId") required this.groupId, super.key});

  final String groupId;
  final String thingId;

  @override
  State<ThingScreen> createState() => _ThingScreenState();
}

class _ThingScreenState extends State<ThingScreen> {
  //ALL THE VALUES OF THE THING THAT WILL BE EDITED AND LATER, SAVED:
  String? name;
  String? description;
  double? importance;
  Set<String>? needs;
  Duration? durationMin, durationMax;
  DateTime? startDate, endDate;
  WeeklySchedule? weeklySchedule;
  FrequencyData? frequency;
  List<DateTime>? completionDates;
  Set<Dependency>? dependencies;
  Map<Dependency, ThingFS>? dependants;

  // PAGE CONFIGURATION VARIABLES
  final ValueNotifier<bool> savingNotifier = ValueNotifier<bool>(false);
  final ValueNotifier<String?> forbidingSaveErrorNotifier = ValueNotifier<String?>(null);

  @override
  void dispose() {
    savingNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThingFS?>(
        valueListenable: ThingRepository().get([widget.thingId]).first,
        builder: (BuildContext context, ThingFS? savedThing, Widget? child) {
          // Every time the savedThing changes, the forbidingSaveError will be updated
          setForbidingSaveErrorsFor(savedThing);

          return ValueListenableBuilder<bool>(
              valueListenable: savingNotifier,
              builder: (context, saving, _) {
                return ValueListenableBuilder(
                  valueListenable: forbidingSaveErrorNotifier,
                  builder: (context, forbiddingSaveError, child) {
                    return SaveBeforeExitWarning(
                      showWarning: _hasModifications(savedThing) && !saving,
                      allowSave: forbiddingSaveError == null,
                      onSave: () => _save(savedThing),
                      currentRouteName: ThingRoute.name,
                      scaffold: child!,
                    );
                  },
                  child: ScaffoldCustom.scrollable(
                    pageTitle: "${localizedText(context).thing(1)} ${localizedText(context).details}",
                    appBar: AppBar(
                      title: Text("${localizedText(context).thing(1)} ${localizedText(context).details}"),
                      actions: [
                        if (kDebugMode)
                          IconButton(
                            tooltip: "Validate save",
                            icon: const Icon(Icons.bug_report_rounded),
                            onPressed: () {
                              String error = setForbidingSaveErrorsFor(savedThing) ?? "No errors found";
                              Debug.log("Validation of save: $error\nCurrent errors: ${forbidingSaveErrorNotifier.value}");
                            },
                          ),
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
                                      onPressed: () => _delete(savedThing),
                                      child: Text(localizedText(context).delete),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                      ],
                    ),
                    floatingActionButton: ValueListenableBuilder(
                        valueListenable: forbidingSaveErrorNotifier,
                        builder: (context, forbidingSaveError, _) {
                          return FloatingButtonVisibility(
                            visible: forbidingSaveError == null,
                            child: FloatingActionButton.extended(
                              enableFeedback: !saving,
                              onPressed: saving ? null : () => _save(savedThing).then((_) => AppRouter().maybePopOnNextFrame()),
                              tooltip: localizedText(context).saveTheFem(localizedText(context).thing(1)),
                              label: Row(
                                children: [const Icon(Icons.save_rounded), Text("  ${localizedText(context).save} ")], // Spaces for proper positioning of icon-text inside the button
                              ),
                            ),
                          );
                        }),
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
                                    const Gap.vertical(),
                                    Hero(
                                      tag: "thing-${widget.thingId}",
                                      child: DataWidget.inCard(
                                        title: null,
                                        editor: TextFormFieldCustom(
                                          initialValue: savedThing?.name,
                                          onUpdate: (text) {
                                            name = text;
                                            setForbidingSaveErrorsFor(savedThing);
                                          },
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
                                          description = text;
                                          setForbidingSaveErrorsFor(savedThing);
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
                                        onUpdate: (newValue) {
                                          durationMin = newValue?.min;
                                          durationMax = newValue?.max;
                                          setForbidingSaveErrorsFor(savedThing);
                                        },
                                      ),
                                    ),
                                    const Gap.vertical(),
                                    DataWidget.inCard(
                                      title: localizedText(context).importance(1),
                                      editor: ImportanceEditor(initialValue: savedThing?.importance, onUpdate: (newValue) => importance = newValue),
                                    ),
                                    const Gap.vertical(),
                                    DataWidget.inCard(
                                      title: localizedText(context).need(2),
                                      helpMessage: localizedText(context).needsLongDescription,
                                      editor: NeedsEditor(
                                        initialValue: savedThing?.needs,
                                        onUpdate: (newValue) {
                                          needs = newValue;
                                          setForbidingSaveErrorsFor(savedThing);
                                        },
                                      ),
                                    ),
                                    const Gap.vertical(),
                                    DataWidget.inCard(
                                      title: localizedText(context).frequency,
                                      helpMessage: localizedText(context).frequencyDescription,
                                      center: true,
                                      editor: FrequencyEditor(
                                        initialValue: savedThing == null ? null : FrequencyData.fromThing(savedThing),
                                        onUpdate: (newValue) {
                                          frequency = newValue;
                                          if (savedThing != null) warnIfDependantWillBeEternallyBlocked(savedThing);
                                          setForbidingSaveErrorsFor(savedThing);
                                        },
                                      ),
                                    ),
                                    const Gap.vertical(),
                                    DataWidget.inCard(
                                      title: localizedText(context).scheduleThing,
                                      helpMessage: localizedText(context).scheduleThingDescription,
                                      editor: ScheduleEditor(
                                        initialValue: savedThing == null ? null : ScheduleData.fromThing(savedThing),
                                        onUpdate: (newValue) {
                                          startDate = newValue.start;
                                          weeklySchedule = newValue.weeklySchedule.isNullOrEmpty ? null : newValue.weeklySchedule.copy();
                                          setForbidingSaveErrorsFor(savedThing);
                                        },
                                      ),
                                    ),
                                    const Gap.vertical(),
                                    DataWidget.inCard(
                                        title: localizedText(context).requiredThings,
                                        editor: DependenciesRequiredEditor(
                                          thingId: savedThing?.id,
                                          groupId: savedThing?.groupId,
                                          initialValue: savedThing?.dependencies,
                                          onUpdate: (newValue) {
                                            dependencies = newValue;
                                            if (savedThing != null) {
                                              warnIfCircularDependencies(savedThing);
                                              warnIfDependencyWillBeEternallyBlocked(savedThing);
                                            }
                                            setForbidingSaveErrorsFor(savedThing);
                                          },
                                        )),
                                    const Gap.vertical(),
                                    DataWidget.inCard(
                                        title: localizedText(context).requiredThings,
                                        // Note: This editor won't have real time updates since in this widget we are not listening (using the value notifier) to the dependants
                                        editor: DependenciesDependantEditor(
                                          thingId: savedThing?.id,
                                          groupId: savedThing?.groupId,
                                          initialValue: savedThing?.dependantsOfThing(),
                                          onUpdate: (newValue) {
                                            dependants = newValue;
                                            if (savedThing != null) {
                                              warnIfCircularDependencies(savedThing);
                                              warnIfDependantWillBeEternallyBlocked(savedThing);
                                            }
                                            setForbidingSaveErrorsFor(savedThing);
                                          },
                                        )),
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
                                                            onUpdate: (List<DateTime> newValue) {
                                                              completionDates = completionDates ?? [];
                                                              completionDates?.removeWhere((element) => element.isSameDay(selectedDate));
                                                              completionDates?.addAll(newValue);
                                                              completionDates?.sort();
                                                              setForbidingSaveErrorsFor(savedThing);
                                                            },
                                                          ));
                                                    },
                                            )),
                                          ],
                                        ),
                                      ),
                                    ),
                                    const Gap.vertical(),
                                    ValueListenableBuilder(
                                        valueListenable: forbidingSaveErrorNotifier,
                                        builder: (context, forbidingSaveError, _) {
                                          return Column(
                                            crossAxisAlignment: CrossAxisAlignment.center,
                                            children: [
                                              if (forbidingSaveError != null) Text(forbidingSaveError, style: ThemeCustom.textTheme(context).bodySmall?.copyWith(color: ThemeCustom.colorScheme(context).error)),
                                              if (forbidingSaveError != null) const Gap.vertical(),
                                              FilledButton(
                                                onPressed: saving || forbidingSaveError != null ? null : () => _save(savedThing).then((_) => AppRouter().maybePopOnNextFrame()),
                                                child: Text(localizedText(context).saveTheFem(localizedText(context).thing(1))),
                                              ),
                                            ],
                                          );
                                        }),
                                    const Gap.vertical(),
                                  ],
                                ),
                        ),
                      );
                    },
                  ),
                );
              });
        });
  }

// ----------------------------------- //
// -------------- LOGIC -------------- //
// ----------------------------------- //

  /// Returns a thing with all the modifications applied to it
  ThingFS _getUpdated(ThingFS savedThing) {
    return savedThing.copyWith(
      name: name ?? savedThing.name,
      description: description ?? savedThing.description,
      importance: importance ?? savedThing.importance,
      needs: needs ?? savedThing.needs,
      durationMin: durationMin ?? savedThing.durationMin,
      durationMax: durationMax ?? savedThing.durationMax,
      startDate: startDate ?? savedThing.startDate,
      finishDate: frequency != null ? frequency!.finishDate : savedThing.finishDate,
      weeklySchedule: weeklySchedule ?? savedThing.weeklySchedule,
      repetitions: frequency != null ? frequency!.repetitions : savedThing.repetitions,
      repetitionsUnit: frequency != null ? frequency!.repetitionsUnit : savedThing.repetitionsUnit,
      wait: frequency != null ? frequency!.wait : savedThing.wait,
      waitUnit: frequency != null ? frequency!.waitUnit : savedThing.waitUnit,
      completionDates: completionDates ?? savedThing.completionDates,
      dependencies: dependencies ?? savedThing.dependencies,
    );
  }

  /// Check if anything has been modified since the last save
  bool _hasModifications(ThingFS? savedThing) {
    if (savedThing == null) return false;
    // This condition won't work perfectly if the user is accessing the screen using only the group/thing ids (without a ThingFS object).
    // If so, it will be interpreted as the thing having modifications, even if the user didn't change anything.
    ThingFS newThing = _getUpdated(savedThing);
    return newThing != savedThing;
  }

  /// Mostly used to enable the click on "save buttons", for example, to determining if the floating action button (FAB) should be visible or not
  String? setForbidingSaveErrorsFor(ThingFS? savedThing) {
    String? invalidationErrors;

    if (savedThing == null) invalidationErrors ??= localizedText(context).loading(localizedText(context).thing(1));
    if (!_hasModifications(savedThing)) invalidationErrors ??= localizedText(context).nothingToSave;
    invalidationErrors ??= _getUpdated(savedThing!).getInvalidErrors(context);

    forbidingSaveErrorNotifier.value = invalidationErrors;
    return invalidationErrors;
  }

  /// Saves the thing with the modifications to the database
  Future<void> _save(ThingFS? savedThing) async {
    if (savedThing == null) {
      Debug.logError("Trying to update a thing that is null, this probably means that no check for allowed saving was done");
      return;
    }

    Debug.logWarningIf(setForbidingSaveErrorsFor(savedThing) != null, "Trying to save a thing not allowed to be saved becayse of: ${forbidingSaveErrorNotifier.value}");

    savingNotifier.value = true;

    ThingFS newThing = _getUpdated(savedThing);
    await ThingRepository().set(objects: {newThing}, parentDocumentIds: [newThing.groupId]);

    // No need to set the savingNotifier to false, since the page will be popped. Setting it to false makes the "SaveBeforeExitWarning" to be shown
    // savingNotifier.value = false;
  }

  Future<bool> warnIfCircularDependencies(ThingFS savedThing) async {
    if (_getUpdated(savedThing).hasCircularDependencies) {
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
      return true;
    }
    return false;
  }

  Future<bool> warnIfDependencyWillBeEternallyBlocked(ThingFS savedThing) async {
    var problematicDependencies = _getUpdated(savedThing).getDependenciesThatAreRequiredToBeFullyFinishedButCannotBeFullyFinished();

    if (problematicDependencies.isNotEmpty) {
      // Show alert dialog warning of the issue
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(localizedText(context).warning),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(localizedText(context).hasDependenciesThatAreRequiredToBeFullyFinishedButCannotBeFullyFinished),
              const Gap.verticalNewSection(),
              Text("${localizedText(context).thing(2)}:"),
              const Gap.vertical(),
              ...problematicDependencies.entries.map((entry) => MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: GestureDetector(
                      onTap: () => AppRouter().navigate(ThingRoute(thingId: entry.value.id!, groupId: entry.value.groupId)),
                      child: Text("• ${entry.value.nameFormatted}", style: ThemeCustom.textTheme(context).bodyMedium),
                    ),
                  )),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => AppRouter().maybePop(),
              child: Text(localizedText(context).accept),
            ),
          ],
        ),
      );
      return true;
    }
    return false;
  }

  Future<bool> warnIfDependantWillBeEternallyBlocked(ThingFS savedThing) async {
    var problematicDependants = _getUpdated(savedThing).getDependantsBlockedBecauseRequireThisThingToBeFullyFinished();

    if (problematicDependants.isNotEmpty) {
      // Show alert dialog warning of the issue
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(localizedText(context).warning),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(localizedText(context).hasDependantsBlockedBecauseRequireThisThingToBeFullyFinished),
              const Gap.verticalNewSection(),
              Text("${localizedText(context).thing(2)}:"),
              const Gap.vertical(),
              ...problematicDependants.entries.map((entry) => MouseRegion(
                    cursor: SystemMouseCursors.click,
                    child: GestureDetector(
                      onTap: () => AppRouter().navigate(ThingRoute(thingId: entry.value.id!, groupId: entry.value.groupId)),
                      child: Text("• ${entry.value.nameFormatted}", style: ThemeCustom.textTheme(context).bodyMedium),
                    ),
                  )),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => AppRouter().maybePop(),
              child: Text(localizedText(context).accept),
            ),
          ],
        ),
      );
      return true;
    }
    return false;
  }

  /// Soft deletes the thing and pops the page
  void _delete(ThingFS savedThing) {
    ThingRepository().deleteSoftSwitch(thing: savedThing, forceDeleted: true);
    AppRouter().popUntilPoppedRouteWithName(ThingRoute.name);
  }
}
