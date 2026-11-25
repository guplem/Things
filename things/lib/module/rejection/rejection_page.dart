import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/global/widgets/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/module/auth/logged_user_service.dart";
import "package:things/module/dependency/data/dependency.dart";
import "package:things/module/dependency/dependencies_required_editor.dart";
import "package:things/module/dependency/dependency_helper.dart";
import "package:things/module/duration/duration_editor.dart";
import "package:things/module/duration/min_max_duration.dart";
import "package:things/module/frequency/frequency_data.dart";
import "package:things/module/frequency/frequency_editor.dart";
import "package:things/module/importance/importance_editor.dart";
import "package:things/module/need/needs_editor.dart";
import "package:things/module/schedule/schedule_data.dart";
import "package:things/module/schedule/schedule_editor.dart";
import "package:things/module/search/section/model/search_filter.dart";
import "package:things/module/thing/data/thing_fs.dart";
import "package:things/module/thing/data/thing_reference.dart";
import "package:things/module/thing/data/thing_repository.dart";
import "package:things/module/thing/status_editor.dart";
import "package:things/module/user/data/user_repository.dart";
import "package:things/router/app_router.dart";
import "package:things/router/app_router.gr.dart";
import "package:things/theme/app_icons.dart";
import "package:things/theme/theme_custom.dart";

@RoutePage()
class RejectionPage extends StatefulWidget {
  const RejectionPage({@PathParam("thingId") required this.thingId, @PathParam("groupId") required this.groupId, super.key});

  final String groupId;
  final String thingId;

  @override
  State<RejectionPage> createState() => _RejectionPageState();
}

class _RejectionPageState extends State<RejectionPage> {
  final DateTime timeOfLoadingPage = DateTime.now();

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
                appBar: AppBar(title: Text(localizedText(context).reject), leading: const AppBarBackButton()),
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
                                _rejectThing(
                                  context: context,
                                  thingReference: ThingRef(groupId: widget.groupId, thingId: widget.thingId),
                                  savedThing: savedThing,
                                );
                              },
                        tooltip: "${localizedText(context).save} ${localizedText(context).and} ${localizedText(context).getANewActiveThing}",
                        label: Row(
                          children: [
                            (saving || forbidingSaveError != null) ? const LoadingSpinnerIndicator(small: true) : const Icon(AppIcons.confirm),
                            if (saving) const Gap.horizontal(),
                            Text("  ${localizedText(context).save} ${localizedText(context).and} ${localizedText(context).reject}   "),
                          ], // Spaces for proper positioning of icon-text inside the button
                        ),
                      ),
                    );
                  },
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
                                  icon: const Icon(AppIcons.next),
                                  label: Text(localizedText(context).restore),
                                  onPressed: () => AppRouter().replace(SearchRoute(preselectedFilters: [SearchFilter.deletedId])),
                                ),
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
                                Column(
                                  children: [
                                    const Gap.horizontal(),

                                    //// THING NEED ////
                                    DataWidget.inRejection(
                                      context,
                                      editor: NeedsEditor(
                                        initialValue: savedThing?.needs,
                                        groupId: widget.groupId,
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
                                            warnIfCircularDependencies(context, _getUpdated(savedThing));
                                            warnIfDependencyWillBeEternallyBlocked(context, _getUpdated(savedThing));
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
                                  ],
                                ),
                                TitleSection(localizedText(context).time, padded: true),
                                Column(
                                  children: [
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
                                          if (savedThing != null) warnIfDependantWillBeEternallyBlocked(context, _getUpdated(savedThing));
                                          setForbidingSaveErrorsFor(savedThing);
                                          isFinished = newValue != null && (newValue.isInfinite || newValue.repetitions > 1);
                                        },
                                      ),
                                      image: Image.asset("assets/images/frequency.png"),
                                      title: localizedText(context).tooMuchFrequencyTitle,
                                      explanation: localizedText(context).tooMuchFrequencyExplanation,
                                    ),

                                    //// --- end --- ////
                                    const Gap.horizontal(),
                                  ],
                                ),
                                TitleSection(localizedText(context).propertiesOfSomethingSomething(localizedText(context).thing(1)), padded: true),
                                Column(
                                  children: [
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
                                            : savedThing?.temporallyOrFullyFinished(date: DateTime.now()) ?? false
                                            ? Status.complete
                                            : null,
                                        disableCompleteOption: savedThing?.temporallyOrFullyFinished(date: DateTime.now()) ?? true,
                                        allowDeselectComplete: !(savedThing?.temporallyOrFullyFinished(date: DateTime.now()) ?? true),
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
                                  ],
                                ),
                                const SizedBox(height: ThemeCustom.spaceVertical),
                                const SizedBox(height: ThemeCustom.spaceVertical),
                                ValueListenableBuilder(
                                  valueListenable: forbidingSaveErrorNotifier,
                                  builder: (context, forbidingSaveError, _) {
                                    return SizedBox(
                                      width: double.infinity,
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.end,
                                        children: [
                                          if (_hasModifications(savedThing) && forbidingSaveError != null)
                                            Text(
                                              forbidingSaveError,
                                              style: ThemeCustom.textTheme(
                                                context,
                                              ).bodySmall?.copyWith(color: ThemeCustom.colorScheme(context).error),
                                            ),
                                          if (_hasModifications(savedThing) && forbidingSaveError != null) const Gap.vertical(),
                                          _hasModifications(savedThing)
                                              ? FilledButton.tonalIcon(
                                                  onPressed: (savedThing == null || saving || forbidingSaveError != null)
                                                      ? null
                                                      : () {
                                                          _save(savedThing);
                                                          _rejectThing(
                                                            context: context,
                                                            thingReference: ThingRef(thingId: widget.thingId, groupId: widget.groupId),
                                                            savedThing: savedThing,
                                                          );
                                                        },
                                                  icon: const Icon(AppIcons.confirm),
                                                  label: Text(
                                                    "${localizedText(context).save} ${localizedText(context).and} ${localizedText(context).reject} ${localizedText(context).thing(1)}",
                                                  ),
                                                )
                                              : FilledButton.tonalIcon(
                                                  onPressed: (savedThing == null || saving)
                                                      ? null
                                                      : () => _rejectThing(
                                                          context: context,
                                                          thingReference: ThingRef(thingId: widget.thingId, groupId: widget.groupId),
                                                          savedThing: savedThing,
                                                        ),
                                                  icon: const Icon(AppIcons.renew),
                                                  label: Text(localizedText(context).reject),
                                                ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                                const SizedBox(height: ThemeCustom.spaceVertical),
                              ],
                            ),
                    ),
                  );
                },
              ),
            );
          },
        );
      },
    );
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
    if ((isDeleted ?? false) && !newThing.temporallyOrFullyFinished(date: DateTime.now())) newThing = newThing.copyWith(deletionDate: DateTime.now());
    if ((isFinished ?? false) && !newThing.temporallyOrFullyFinished(date: DateTime.now())) {
      newThing = newThing.copyWith(completionDates: [...newThing.completionDates, DateTime.now()]);
    }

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

    Debug.logWarningIf(
      setForbidingSaveErrorsFor(savedThing) != null,
      "Trying to reject/save a thing not allowed to be saved because of: ${forbidingSaveErrorNotifier.value}",
    );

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
        // Mark newly added needs as unmet (not covered) for the user
        final Set<String> newlyAddedNeeds = needs!.difference(savedThing.needs);
        if (newlyAddedNeeds.isNotEmpty) {
          final Map<String, Set<String>> currentUnmetNeeds = LoggedUserService().userNotifier.value!.unmetNeeds;
          final Set<String> unmetForGroup = currentUnmetNeeds[savedThing.groupId] ?? <String>{};
          final Set<String> updatedUnmetForGroup = unmetForGroup.union(newlyAddedNeeds);
          allFutures.add(UserRepository().updateUnmetNeedsForGroup(groupId: savedThing.groupId, unmetNeedIds: updatedUnmetForGroup));
        }
      }

      // Duration
      if (durationMin != null && durationMax != null && (durationMin != savedThing.durationMin || durationMax != savedThing.durationMax)) {
        allFutures.add(ThingRepository().durationChange(thingReference: savedThing.asRef(), durationMin: durationMin!, durationMax: durationMax!));
        if (LoggedUserService().userNotifier.value!.sessionDuration == null ||
            LoggedUserService().userNotifier.value!.sessionDuration! > newThing.expectedDuration) {
          allFutures.add(UserRepository().updateSessionDuration(newSessionDuration: newThing.expectedDuration));
        }
      }

      // Completed
      if ((isFinished ?? false) && !savedThing.temporallyOrFullyFinished(date: DateTime.now())) {
        allFutures.add(ThingRepository().completed(thing: savedThing));
      }

      // Schedule
      if (schedule != null) {
        ScheduleData newSchedule = ScheduleData(start: schedule!.start, weeklySchedule: schedule!.weeklySchedule);
        if (newSchedule != ScheduleData.fromThing(savedThing)) {
          allFutures.add(ThingRepository().scheduleChange(thingReference: savedThing.asRef(), schedule: newSchedule));
        }
      }

      // Importance
      if (importance != null && importance != savedThing.importance) {
        allFutures.add(ThingRepository().importanceChange(thingReference: savedThing.asRef(), importance: importance!));
        // If the user sets a higher importance for the rejected thing, and that importance is higher than
        // the current minimum importance required, update the minimum importance required.
        // This means the user wants to avoid things of lower importance than the rejected thing.
        final double currentMinImportance = LoggedUserService().userNotifier.value?.minimumImportanceRequired ?? 0.0;
        if (importance! > currentMinImportance) {
          allFutures.add(UserRepository().updateMinimumImportanceRequired(newMinimumImportance: importance!));
        }
      }

      // Frequency
      if (frequency != null) {
        FrequencyData newFrequency = FrequencyData(
          waitUnit: frequency!.waitUnit,
          repetitionsUnit: frequency!.repetitionsUnit,
          repetitions: frequency!.repetitions,
          wait: frequency!.wait,
        );
        if (newFrequency != FrequencyData.fromThing(savedThing)) {
          allFutures.add(ThingRepository().frequencyChange(thingReference: savedThing.asRef(), frequency: newFrequency));
        }
      }

      // Await for all to finish
      await Future.wait(allFutures);
    }

    if (_willBeDeleted(savedThing)) _deleteWarning(savedThing);

    // No need to set the savingNotifier to false, since the page will be popped. Setting it to false makes the "SaveBeforeExitWarning" to be shown
    // savingNotifier.value = false;
  }

  bool _willBeDeleted(ThingFS savedThing) => (isDeleted ?? false) && !savedThing.temporallyOrFullyFinished(date: DateTime.now());

  void _deleteWarning(ThingFS savedThing) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(localizedText(context).warning),
        content: Text(localizedText(context).deleteWarning(savedThing.nameFormatted)),
        actions: [
          TextButton(onPressed: () => AppRouter().maybePop(), child: Text(localizedText(context).cancel)),
          FilledButton(onPressed: () => _delete(savedThing), child: Text(localizedText(context).delete)),
        ],
      ),
    );
  }

  /// Soft deletes the thing and pops the page
  void _delete(ThingFS savedThing) {
    ThingRepository().deleteSoftSwitch(thing: savedThing, forceDeleted: true);
    AppRouter().popUntilPoppedRouteWithName(RejectionRoute.name);
  }

  void _rejectThing({
    required BuildContext context,
    required ThingRef thingReference,
    rejectingWithoutModificationsWarning = true,
    required ThingFS? savedThing,
  }) {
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
              FilledButton(onPressed: () => AppRouter().maybePop(), child: Text(localizedText(context).cancel)),
              TextButton(
                onPressed: () {
                  _rejectThing(
                    context: context,
                    thingReference: ThingRef(thingId: widget.thingId, groupId: widget.groupId),
                    rejectingWithoutModificationsWarning: false,
                    savedThing: savedThing,
                  );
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
