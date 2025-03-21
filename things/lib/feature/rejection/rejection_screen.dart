import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "package:things/feature/search/section/model/search_filter.dart";
import "package:things/global/widgets/library.dart";
import "package:things/feature/dependency/data/dependency.dart";
import "package:things/feature/dependency/dependencies_required_editor.dart";
import "package:things/feature/duration/min_max_duration.dart";
import "package:things/feature/frequency/frequency_data.dart";
import "package:things/feature/frequency/frequency_editor.dart";
import "package:things/feature/importance/importance_editor.dart";
import "package:things/feature/need/needs_editor.dart";
import "package:things/feature/schedule/schedule_data.dart";
import "package:things/feature/schedule/schedule_editor.dart";
import "package:things/feature/thing/data/thing_repository.dart";
import "package:things/feature/thing/status_editor.dart";
import "package:things/feature/thing/data/thing_fs.dart";
import "package:things/feature/thing/data/thing_reference.dart";
import "package:things/feature/user/data/user_repository.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/router/app_router.dart";
import "package:things/router/app_router.gr.dart";
import "package:things/theme/theme_custom.dart";
import "package:things/feature/auth/logged_user_service.dart";
import "package:things/feature/duration/duration_editor.dart";
import "package:things/flutter_essentials/library.dart";

@RoutePage()
class RejectionScreen extends StatefulWidget {
  const RejectionScreen({@PathParam("thingId") required this.thingId, @PathParam("groupId") required this.groupId, super.key});

  final String groupId;
  final String thingId;

  @override
  State<RejectionScreen> createState() => _RejectionScreenState();
}

class _RejectionScreenState extends State<RejectionScreen> {
  final DateTime timeOfLoadingScreen = DateTime.now();

  //ALL THE VALUES OF THE THING THAT WILL BE EDITED AND LATER, SAVED:
  Set<String>? needs;
  double? importance;
  Duration? durationMin, durationMax;
  bool? isFinished, isDeleted;
  ScheduleData? schedule;
  FrequencyData? frequency;
  Set<Dependency>? dependencies;

  // PAGE CONFIGURATION VARIABLES - using ValueNotifier for UI state
  final ValueNotifier<bool> savingNotifier = ValueNotifier<bool>(false);
  final ValueNotifier<String?> forbidingSaveErrorNotifier = ValueNotifier<String?>(null);

  @override
  void dispose() {
    savingNotifier.dispose();
    forbidingSaveErrorNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThingFS?>(
        valueListenable: ThingRepository().get([widget.thingId]).first,
        builder: (BuildContext context, ThingFS? savedThing, Widget? child) {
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
                      currentRouteName: RejectionRoute.name,
                      scaffold: child!,
                    );
                  },
                  child: ScaffoldCustom.scrollable(
                    pageTitle: localizedText(context).reject,
                    appBar: AppBar(title: Text(localizedText(context).reject)),
                    floatingActionButton: ValueListenableBuilder(
                        valueListenable: forbidingSaveErrorNotifier,
                        builder: (context, forbidingSaveError, _) {
                          return FloatingButtonVisibility(
                            visible: forbidingSaveError == null,
                            child: FloatingActionButton.extended(
                              enableFeedback: !saving,
                              onPressed: saving
                                  ? null
                                  : () {
                                      _save(savedThing);
                                      _rejectThing(context: context, thingReference: ThingRef(groupId: widget.groupId, thingId: widget.thingId), savedThing: savedThing);
                                    },
                              tooltip: "${localizedText(context).save} ${localizedText(context).and} ${localizedText(context).getANewActiveThing}",
                              label: Row(
                                children: [
                                  (saving || forbidingSaveError != null) ? const LoadingSpinnerIndicator(small: true) : const Icon(Icons.published_with_changes_rounded),
                                  if (saving) const Gap.horizontal(),
                                  Text("  ${localizedText(context).save} ${localizedText(context).and} ${localizedText(context).reject}   ")
                                ], // Spaces for proper positioning of icon-text inside the button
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
                                      onPressed: () => AppRouter().replace(SearchRoute(preselectedFilters: [SearchFilter.deletedId])),
                                    )
                                  ],
                                )
                              : Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Gap.vertical(),
                                    OutlinedCard(
                                      child: SizedBox(
                                        width: double.infinity,
                                        child: Padding(
                                          padding: ThemeCustom.paddingHorizontal,
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              TitleOfCard(title: localizedText(context).thing(1), padding: false),
                                              ShimmerEffect.lines(enabled: savedThing == null, lines: 2, child: Text(savedThing?.nameFormatted ?? "")),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                    const Gap.vertical(),
                                    TitleSection(localizedText(context).dependency(1), padded: true),
                                    Column(children: [
                                      const Gap.horizontal(),

                                      //// THING NEED ////

                                      DataWidget.inRejection(
                                        context,
                                        editor: NeedsEditor(
                                          initialValue: savedThing?.needs,
                                          onUpdate: (Set<String> newValue) {
                                            needs = newValue;
                                            setForbidingSaveErrorsFor(savedThing);
                                          },
                                        ),
                                        title: localizedText(context).thingNeedsRejectionTitle,
                                        explanation: localizedText(context).thingNeedsRejectionExplanation,
                                        image: Image.asset("assets/images/need.png"),
                                        selectedText: localizedText(context).thingTimeRejectionSelected,
                                      ),

                                      //// --- end --- ////

                                      //// THING REQUIREMENTS ////

                                      DataWidget.inRejection(
                                        context,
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
                                        ),
                                        image: Image.asset("assets/images/dependency.png"),
                                        title: localizedText(context).thingDependencyRejectionTitle,
                                        explanation: localizedText(context).thingDependencyRejectionExplanation,
                                      ),

                                      //// --- end --- ////

                                      const Gap.horizontal(),
                                    ]),
                                    TitleSection(localizedText(context).time, padded: true),
                                    Column(children: [
                                      const Gap.horizontal(),

                                      //// THING DURATION ////

                                      DataWidget.inRejection(
                                        context,
                                        editor: DurationEditor(
                                          initialValue: savedThing?.expectedDuration,
                                          emptySelectionAllowed: true,
                                          onUpdate: (MinMaxDuration? newValue) {
                                            durationMin = newValue?.min;
                                            durationMax = newValue?.max;
                                            setForbidingSaveErrorsFor(savedThing);
                                          },
                                        ),
                                        title: localizedText(context).thingTimeRejectionTitle,
                                        explanation: localizedText(context).thingTimeRejectionExplanation,
                                        image: Image.asset("assets/images/time1.png"),
                                        selectedText: localizedText(context).thingTimeRejectionSelected,
                                      ),

                                      //// --- end --- ////

                                      //// SCHEDULE (now can't be done) ////

                                      DataWidget.inRejection(
                                        context,
                                        editor: ScheduleEditor(
                                          initialValue: savedThing == null ? null : ScheduleData.fromThing(savedThing),
                                          onUpdate: (ScheduleData newValue) {
                                            schedule = newValue;
                                            setForbidingSaveErrorsFor(savedThing);
                                          },
                                        ),
                                        image: Image.asset("assets/images/schedule.png"),
                                        title: localizedText(context).canNotBeDoneNowTitle,
                                        explanation: localizedText(context).canNotBeDoneNowExplanation,
                                      ),

                                      //// --- end --- ////

                                      //// FREQUENCY (done not oo long ago, probably) ////

                                      DataWidget.inRejection(
                                        context,
                                        editor: FrequencyEditor(
                                          initialValue: savedThing == null ? null : FrequencyData.fromThing(savedThing),
                                          onUpdate: (newValue) {
                                            frequency = newValue;
                                            if (savedThing != null) warnIfDependantWillBeEternallyBlocked(savedThing);
                                            setForbidingSaveErrorsFor(savedThing);
                                          },
                                        ),
                                        image: Image.asset("assets/images/frequency.png"),
                                        title: localizedText(context).tooMuchFrequencyTitle,
                                        explanation: localizedText(context).tooMuchFrequencyExplanation,
                                      ),

                                      //// --- end --- ////

                                      const Gap.horizontal(),
                                    ]),
                                    TitleSection(localizedText(context).propertiesOfSomethingSomething(localizedText(context).thing(1)), padded: true),
                                    Column(children: [
                                      const Gap.horizontal(),

                                      //// IMPORTANCE ////

                                      DataWidget.inRejection(
                                        context,
                                        editor: ImportanceEditor(
                                          initialValue: savedThing?.importance,
                                          onUpdate: (newValue) {
                                            importance = newValue;
                                            setForbidingSaveErrorsFor(savedThing);
                                          },
                                        ),
                                        image: Image.asset("assets/images/importance.png"),
                                        title: localizedText(context).thingImportanceRejectionTitle,
                                        explanation: localizedText(context).thingImportanceRejectionExplanation,
                                      ),

                                      //// --- end --- ////

                                      //// STATUS (complete, delete, ...) ////

                                      DataWidget.inRejection(
                                        context,
                                        editor: StatusEditor(
                                          initialValue: savedThing?.deletionDate != null
                                              ? Status.delete
                                              : savedThing?.temporallyOrFullyFinished() ?? false
                                                  ? Status.complete
                                                  : null,
                                          disableCompleteOption: savedThing?.temporallyOrFullyFinished() ?? true,
                                          allowDeselectComplete: !(savedThing?.temporallyOrFullyFinished() ?? true),
                                          disableDeleteOption: savedThing == null ? true : savedThing.deletionDate != null,
                                          allowDeselectDelete: savedThing == null ? false : savedThing.deletionDate == null,
                                          onUpdate: (newValue) {
                                            isDeleted = newValue == Status.delete;
                                            isFinished = newValue == Status.complete;
                                            setForbidingSaveErrorsFor(savedThing);
                                          },
                                        ),
                                        image: Image.asset("assets/images/done2.png"),
                                        title: localizedText(context).thingStatusRejectionTitle,
                                        explanation: localizedText(context).thingStatusRejectionExplanation,
                                      ),

                                      //// --- end --- ////

                                      const Gap.horizontal(),
                                    ]),
                                    const SizedBox(
                                      height: ThemeCustom.spaceVertical,
                                    ),
                                    const SizedBox(
                                      height: ThemeCustom.spaceVertical,
                                    ),
                                    ValueListenableBuilder(
                                        valueListenable: forbidingSaveErrorNotifier,
                                        builder: (context, forbidingSaveError, _) {
                                          return Column(
                                            crossAxisAlignment: CrossAxisAlignment.center,
                                            children: [
                                              if (_hasModifications(savedThing) && forbidingSaveError != null) Text(forbidingSaveError, style: ThemeCustom.textTheme(context).bodySmall?.copyWith(color: ThemeCustom.colorScheme(context).error)),
                                              if (_hasModifications(savedThing) && forbidingSaveError != null) const Gap.vertical(),
                                              _hasModifications(savedThing)
                                                  ? FilledButton.tonalIcon(
                                                      onPressed: (savedThing == null || saving || forbidingSaveError != null)
                                                          ? null
                                                          : () {
                                                              _save(savedThing);
                                                              _rejectThing(context: context, thingReference: ThingRef(thingId: widget.thingId, groupId: widget.groupId), savedThing: savedThing);
                                                            },
                                                      icon: const Icon(Icons.published_with_changes_rounded),
                                                      label: Text("${localizedText(context).save} ${localizedText(context).and} ${localizedText(context).reject} ${localizedText(context).thing(1)}"),
                                                    )
                                                  : FilledButton.tonalIcon(
                                                      onPressed: (savedThing == null || saving) ? null : () => _rejectThing(context: context, thingReference: ThingRef(thingId: widget.thingId, groupId: widget.groupId), savedThing: savedThing),
                                                      icon: const Icon(Icons.autorenew_rounded),
                                                      label: Text(localizedText(context).reject),
                                                    ),
                                            ],
                                          );
                                        }),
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
    ThingFS newThing = savedThing.copyWith(
      importance: importance ?? savedThing.importance,
      durationMin: durationMin ?? savedThing.durationMin,
      durationMax: durationMax ?? savedThing.durationMax,
      needs: needs ?? savedThing.needs,
      finishDate: frequency != null ? frequency!.finishDate : savedThing.finishDate,
      startDate: schedule != null ? schedule!.start : savedThing.startDate,
      weeklySchedule: schedule != null ? schedule!.weeklySchedule : savedThing.weeklySchedule,
      repetitions: frequency != null ? frequency!.repetitions : savedThing.repetitions,
      repetitionsUnit: frequency != null ? frequency!.repetitionsUnit : savedThing.repetitionsUnit,
      wait: frequency != null ? frequency!.wait : savedThing.wait,
      waitUnit: frequency != null ? frequency!.waitUnit : savedThing.waitUnit,
      dependencies: dependencies ?? savedThing.dependencies,
    );

    // Completion and deletion should never be removed in the rejection page. Feature not supported. It can only be added a completion or deletion date.
    if ((isDeleted ?? false) && !newThing.temporallyOrFullyFinished()) newThing = newThing.copyWith(deletionDate: DateTime.now());
    if ((isFinished ?? false) && !newThing.temporallyOrFullyFinished()) newThing = newThing.copyWith(completionDates: [...newThing.completionDates, DateTime.now()]);

    return newThing;
  }

  /// Check if anything has been modified since the last save
  bool _hasModifications(ThingFS? savedThing) {
    if (savedThing == null) return false;
    // This condition won't work perfectly if the user is accessing the screen using only the group/thing ids (without a ThingFS object).
    // If so, it will be interpreted as the thing having modifications, even if the user didn't change anything.
    ThingFS newThing = _getUpdated(savedThing);
    return newThing != savedThing;
  }

  // bool _allowSave(ThingFS? savedThing) => savedThing != null && _hasModifications(savedThing) && _getUpdated(savedThing).getInvalidErrors(context) == null;

  /// Saves the thing with the modifications to the database
  Future<void> _save(ThingFS? savedThing) async {
    if (savedThing == null) {
      Debug.logError("Trying to update a thing that is null, this probably means that no check for allowed saving was done");
      return;
    }

    Debug.logWarningIf(setForbidingSaveErrorsFor(savedThing) != null, "Trying to reject/save a thing not allowed to be saved because of: ${forbidingSaveErrorNotifier.value}");

    savingNotifier.value = true;

    ThingFS newThing = _getUpdated(savedThing);
    if (newThing != savedThing) {
      final allFutures = <Future>[];

      //AVOID OVERRIDING the full THING with ThingFS.overrideData(thing: newThing)

      if (dependencies != null && dependencies != savedThing.dependencies) {
        allFutures.add(ThingRepository().dependenciesChange(thingReference: savedThing.asRef(), dependencies: dependencies!));
      }

      // Needs
      if (needs != null && needs != savedThing.needs) {
        allFutures.add(ThingRepository().needsChange(thingReference: savedThing.asRef(), needs: needs!));
        // If LoggedUserService().userNotifier.value!.unmetNeeds doesn't contain one of the needs, it should be added
        if (LoggedUserService().userNotifier.value!.unmetNeeds.any((element) => !needs!.contains(element))) {
          allFutures.add(UserRepository().updateUnmetNeeds(newUnmetNeeds: LoggedUserService().userNotifier.value!.unmetNeeds.union(needs!)));
        }
      }

      // Duration
      if (durationMin != null && durationMax != null && (durationMin != savedThing.durationMin || durationMax != savedThing.durationMax)) {
        allFutures.add(ThingRepository().durationChange(
          thingReference: savedThing.asRef(),
          durationMin: durationMin!,
          durationMax: durationMax!,
        ));
        if (LoggedUserService().userNotifier.value!.sessionDuration == null || LoggedUserService().userNotifier.value!.sessionDuration! > newThing.expectedDuration) {
          allFutures.add(UserRepository().updateSessionDuration(newSessionDuration: newThing.expectedDuration));
        }
      }

      // Completed
      if ((isFinished ?? false) && !savedThing.temporallyOrFullyFinished()) {
        allFutures.add(ThingRepository().completed(thing: savedThing));
      }

      // Schedule
      ScheduleData newSchedule = ScheduleData(start: schedule!.start, weeklySchedule: schedule!.weeklySchedule);
      if (newSchedule != ScheduleData.fromThing(savedThing)) {
        allFutures.add(ThingRepository().scheduleChange(thingReference: savedThing.asRef(), schedule: newSchedule));
      }

      // Importance
      if (importance != null && importance != savedThing.importance) {
        allFutures.add(ThingRepository().importanceChange(thingReference: savedThing.asRef(), importance: importance!));
      }

      // Frequency
      FrequencyData newFrequency = FrequencyData(waitUnit: frequency!.waitUnit, repetitionsUnit: frequency!.repetitionsUnit, repetitions: frequency!.repetitions, wait: frequency!.wait);
      if (newFrequency != FrequencyData.fromThing(savedThing)) {
        allFutures.add(ThingRepository().frequencyChange(thingReference: savedThing.asRef(), frequency: newFrequency));
      }

      // Await for all to finish
      await Future.wait(allFutures);
    }

    if (_willBeDeleted(savedThing)) _deleteWarning(savedThing);

    // No need to set the savingNotifier to false, since the page will be popped. Setting it to false makes the "SaveBeforeExitWarning" to be shown
    // savingNotifier.value = false;
  }

  // TODO: Move this method to a helper class or something so it is not duplicated with the ThingScreen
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

  // TODO: Move this method to a helper class or something so it is not duplicated with the ThingScreen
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

  // TODO: Move this method to a helper class or something so it is not duplicated with the ThingScreen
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

  bool _willBeDeleted(ThingFS savedThing) => (isDeleted ?? false) && !savedThing.temporallyOrFullyFinished();

  void _deleteWarning(ThingFS savedThing) {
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
  }

  /// Soft deletes the thing and pops the page
  void _delete(ThingFS savedThing) {
    ThingRepository().deleteSoftSwitch(thing: savedThing, forceDeleted: true);
    AppRouter().popUntilPoppedRouteWithName(RejectionRoute.name);
  }

  void _rejectThing({required BuildContext context, required ThingRef thingReference, rejectingWithoutModificationsWarning = true, required ThingFS? savedThing}) {
    if (savedThing == null) {
      Debug.logError("Trying to reject a thing that is null, this probably means that no check for allowed saving was done");
      return;
    }

    if (_willBeDeleted(savedThing)) return;

    bool wasModified = _hasModifications(savedThing);

    // Add next frame callback
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!wasModified && rejectingWithoutModificationsWarning) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(localizedText(context).reject),
            content: Text(localizedText(context).rejectWarningWithoutUpdate),
            actions: [
              FilledButton(
                onPressed: () => AppRouter().maybePop(),
                child: Text(localizedText(context).cancel),
              ),
              TextButton(
                onPressed: () {
                  _rejectThing(context: context, thingReference: ThingRef(thingId: widget.thingId, groupId: widget.groupId), rejectingWithoutModificationsWarning: false, savedThing: savedThing);
                },
                child: Text(localizedText(context).reject),
              ),
            ],
          ),
        );
      } else {
        ThingRepository().reject(thingReference: thingReference);
        if (LoggedUserService().userNotifier.value!.activeThing == thingReference.thingId) {
          UserRepository().updateActiveThing(newThing: null, removeActiveThingIfEqualsGivenThing: false);
        }
        AppRouter().popUntilPoppedRouteWithName(RejectionRoute.name);
      }
    });
  }

  String? setForbidingSaveErrorsFor(ThingFS? savedThing) {
    String? invalidationErrors;

    if (savedThing == null) invalidationErrors ??= localizedText(context).loading(localizedText(context).thing(1));
    if (!_hasModifications(savedThing)) invalidationErrors ??= localizedText(context).nothingToSave;
    invalidationErrors ??= _getUpdated(savedThing!).getInvalidErrors(context);

    forbidingSaveErrorNotifier.value = invalidationErrors;
    return invalidationErrors;
  }
}
