import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "package:things/custom_widgets/library.dart";
import "package:things/feature/dependency/data/dependency_repository.dart";
import "package:things/feature/dependency/dependencies_editor.dart";
import "package:things/feature/dependency/data/dependency_fs.dart";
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
  const RejectionScreen({@PathParam("thingId") required this.thingId, @PathParam("groupId") required this.groupId, this.thing, this.requiredDependencies, super.key});

  final String groupId;
  final String thingId;
  final ThingFS? thing;
  final Set<DependencyFS>? requiredDependencies; // Things this thing *requires* (depends) upon to be able to be completed (other thing is required)

  @override
  State<RejectionScreen> createState() => _RejectionScreenState();
}

class _RejectionScreenState extends State<RejectionScreen> {
  // WHAT IS CURRENTLY STORED IN THE DATABASE (theoretically)
  ThingFS? savedThing;
  Set<DependencyFS>? savedRequiredDependencies;

  //ALL THE VALUES OF THE THING THAT WILL BE EDITED AND LATER, SAVED:
  Set<DependencyFS>? requiredDependencies; // Things this thing *requires* (depends) upon to be able to be completed (other thing is required)
  Set<String>? needs;
  double? importance;
  Duration? durationMin, durationMax;
  bool? isFinished, isDeleted;
  DateTime? startDate, endDate;
  WeeklySchedule? weeklySchedule;
  FrequencyData? frequency;

  // PAGE CONFIGURATION VARIABLES
  bool saving = false;
  final DateTime timeOfLoadingScreen = DateTime.now();

  @override
  void initState() {
    super.initState();

    // Load resources
    FlutterShortcuts.ensureResourceLoaded<ThingFS?>(
      resourceOriginal: widget.thing,
      loadFunction: ThingRepository().fetchSingle([widget.groupId, widget.thingId]).future,
      onceLoaded: (thingLoaded) {
        setState(() {
          savedThing = thingLoaded!;
          importance = savedThing?.importance;
          startDate = savedThing?.startDate;
          endDate = savedThing?.endDate;
          weeklySchedule = savedThing?.weeklySchedule?.copy();
          durationMin = savedThing?.durationMin;
          durationMax = savedThing?.durationMax;
          isFinished = savedThing?.temporallyOrFullyFinished();
          isDeleted = savedThing?.deletionDate != null;
          frequency = FrequencyData.fromThing(savedThing!);
          Debug.logDownloaded("Thing loaded: ${savedThing?.id}");
        });
      },
    ).then((_) {
      FlutterShortcuts.ensureResourceLoaded<Set<DependencyFS>>(
        resourceOriginal: widget.requiredDependencies?.toSet(),
        loadFunction: DependencyRepository().dependenciesOfThing(thingRef: savedThing!.asRef()).future,
        onceLoaded: (dependenciesLoaded) => setState(() {
          requiredDependencies = DependencyRepository().getRequiredDependenciesOf(dependenciesBidirectional: dependenciesLoaded ?? {}, thingId: savedThing!.id);
          savedRequiredDependencies = requiredDependencies ?? {};
          Debug.logDownloaded("Loaded requirements (dependencies) of thing: ${savedRequiredDependencies?.length ?? -1} ");
        }),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return SaveBeforeExitWarning(
      showWarning: hasModifications && !saving,
      allowSave: allowSave,
      onSave: _save,
      currentRouteName: RejectionRoute.name,
      scaffold: ScaffoldCustom.scrollable(
        pageTitle: localizedText(context).reject,
        appBar: AppBar(title: Text(localizedText(context).reject)),
        floatingActionButton: hasModifications
            ? FloatingActionButton.extended(
                enableFeedback: !saving,
                onPressed: saving
                    ? null
                    : () {
                        _save();
                        _rejectThing(context: context, thingReference: ThingRef(groupId: widget.groupId, thingId: widget.thingId));
                      },
                tooltip: "${localizedText(context).save} ${localizedText(context).and} ${localizedText(context).getANewActiveThing}",
                label: Row(
                  children: [
                    (saving || !allowSave) ? const LoadingSpinnerIndicator(small: true) : const Icon(Icons.published_with_changes_rounded),
                    if (saving) const Gap.horizontal(),
                    Text("  ${localizedText(context).save} ${localizedText(context).and} ${localizedText(context).reject}   ")
                  ], // Spaces for proper positioning of icon-text inside the button
                ),
              )
            : FloatingActionButton.extended(
                enableFeedback: !saving,
                onPressed: saving ? null : () => _rejectThing(context: context, thingReference: ThingRef(thingId: widget.thingId, groupId: widget.groupId)),
                tooltip: localizedText(context).getANewActiveThing,
                label: Row(
                  children: [(saving) ? const LoadingSpinnerIndicator(small: true) : const Icon(Icons.autorenew_rounded), if (saving) const Gap.horizontal(), Text("  ${localizedText(context).reject} ")], // Spaces for proper positioning of icon-text inside the button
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
                              onUpdate: (Set<String> newValue) => setState(() => needs = newValue),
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
                            editor: DependenciesEditor(
                              manages: DependencyManagement.required,
                              thingId: savedThing?.id,
                              groupId: savedThing?.groupId,
                              initialValue: requiredDependencies,
                              onUpdate: (newValue) => setState(() => requiredDependencies = newValue),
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
                              onUpdate: (MinMaxDuration? newValue) => setState(
                                () {
                                  durationMin = newValue?.min;
                                  durationMax = newValue?.max;
                                },
                              ),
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
                              initialValue: savedThing == null ? null : ScheduleData.fromThing(savedThing!),
                              onUpdate: (ScheduleData newValue) => setState(() {
                                startDate = newValue.start;
                                weeklySchedule = newValue.weeklySchedule.isNullOrEmpty ? null : newValue.weeklySchedule.copy();
                              }),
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
                              initialValue: savedThing == null ? null : FrequencyData.fromThing(savedThing!),
                              onUpdate: (newValue) => setState(() => frequency = newValue),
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
                              onUpdate: (newValue) => setState(() => importance = newValue),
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
                              disableDeleteOption: savedThing == null ? true : savedThing!.deletionDate != null,
                              allowDeselectDelete: savedThing == null ? false : savedThing?.deletionDate == null,
                              onUpdate: (newValue) => setState(() {
                                isDeleted = newValue == Status.delete;
                                isFinished = newValue == Status.complete;
                              }),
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
                        Align(
                          alignment: Alignment.center,
                          //padding: CustomTheme.spaceHorizontal,
                          child: hasModifications
                              ? FilledButton.tonalIcon(
                                  onPressed: (savedThing == null || saving || !allowSave)
                                      ? null
                                      : () {
                                          _save();
                                          _rejectThing(context: context, thingReference: ThingRef(thingId: widget.thingId, groupId: widget.groupId));
                                        },
                                  icon: const Icon(Icons.published_with_changes_rounded),
                                  label: Text("${localizedText(context).save} ${localizedText(context).and} ${localizedText(context).reject} ${localizedText(context).thing(1)}"),
                                )
                              : FilledButton.tonalIcon(
                                  onPressed: (savedThing == null || saving) ? null : () => _rejectThing(context: context, thingReference: ThingRef(thingId: widget.thingId, groupId: widget.groupId)),
                                  icon: const Icon(Icons.autorenew_rounded),
                                  label: Text(localizedText(context).reject),
                                ),
                        ),
                        const SizedBox(
                          height: ThemeCustom.spaceVertical,
                        ),
                      ],
                    ),
            ),
          );
        },
      ),
    );
  }

// ----------------------------------- //
// -------------- LOGIC -------------- //
// ----------------------------------- //

  /// Saves the thing with the modifications to the database
  Future<void> _save() async {
    Debug.logWarningIf(!canBeSaved, "Thing data is invalid, can not be saved.");
    Debug.logWarningIf(!hasModifications, "Thing has not been modified, no need to save.");

    setState(() {
      saving = true;
    });

    ThingFS newThing = getUpdatedThing()!;
    if (newThing != savedThing) {
      //AVOID OVERRIDING the full THING with ThingFS.overrideData(thing: newThing)

      // Needs
      if (needs != null && needs != savedThing!.needs) {
        ThingRepository().needsChange(thingReference: savedThing!.asRef(), needs: needs!);
        // If LoggedUserService().userNotifier.value!.unmetNeeds doesn't contain one of the needs, it should be added
        if (LoggedUserService().userNotifier.value!.unmetNeeds.any((element) => !needs!.contains(element))) {
          UserRepository().updateUnmetNeeds(newUnmetNeeds: LoggedUserService().userNotifier.value!.unmetNeeds.union(needs!));
        }
      }

      // Duration
      if (durationMin != null && durationMax != null && (durationMin != savedThing!.durationMin || durationMax != savedThing!.durationMax)) {
        ThingRepository().durationChange(
          thingReference: savedThing!.asRef(),
          durationMin: durationMin!,
          durationMax: durationMax!,
        );
        if (LoggedUserService().userNotifier.value!.sessionDuration == null || LoggedUserService().userNotifier.value!.sessionDuration! > newThing.expectedDuration) {
          UserRepository().updateSessionDuration(newSessionDuration: newThing.expectedDuration);
        }
      }

      // Completed
      if ((isFinished ?? false) && !savedThing!.temporallyOrFullyFinished()) {
        ThingRepository().completed(thing: savedThing!);
      }

      // Schedule
      ScheduleData newSchedule = ScheduleData(start: startDate, weeklySchedule: weeklySchedule ?? WeeklySchedule());
      if (newSchedule != ScheduleData.fromThing(savedThing!)) {
        ThingRepository().scheduleChange(thingReference: savedThing!.asRef(), schedule: newSchedule);
      }

      // Importance
      if (importance != null && importance != savedThing!.importance) {
        ThingRepository().importanceChange(thingReference: savedThing!.asRef(), importance: importance!);
      }

      // Frequency
      FrequencyData newFrequency = FrequencyData(waitUnit: frequency!.waitUnit, repetitionsUnit: frequency!.repetitionsUnit, repetitions: frequency!.repetitions, wait: frequency!.wait);
      if (newFrequency != FrequencyData.fromThing(savedThing!)) {
        ThingRepository().frequencyChange(thingReference: savedThing!.asRef(), frequency: newFrequency);
      }
    }

    Set<DependencyFS> requiredDependenciesToSave = requiredDependencies ?? {};
    Set<DependencyFS> dependenciesBidirectionalInDatabase = await DependencyRepository().dependenciesOfThing(thingRef: savedThing!.asRef()).future<DependencyFS>();
    Set<DependencyFS> dependenciesRequiredInDatabase = DependencyRepository().getRequiredDependenciesOf(dependenciesBidirectional: dependenciesBidirectionalInDatabase, thingId: widget.thingId);
    Set<DependencyFS> removedDependencies = dependenciesRequiredInDatabase.where((element) => !requiredDependenciesToSave.contains(element)).toSet();

    if (requiredDependenciesToSave.any((dep) => !savedRequiredDependencies!.contains(dep))) {
      DependencyRepository().set(objects: requiredDependenciesToSave);
    }
    DependencyRepository().deleteHard(documentIds: removedDependencies.map((e) => e.id!).toSet());
    if (_willBeDeleted) _deleteWarning();

    setState(() {
      saving = false;
      savedThing = newThing.copyWith(deletionDate: savedThing?.deletionDate); // Deletion date handled by [_delete] method
      savedRequiredDependencies = requiredDependenciesToSave.toSet();
    });
  }

  /// Returns a thing with all the modifications applied to it
  ThingFS? getUpdatedThing() {
    if (savedThing == null) return null;

    ThingFS newThing = savedThing!.copyWith(
      importance: importance ?? savedThing!.importance,
      durationMin: durationMin ?? savedThing!.durationMin,
      durationMax: durationMax ?? savedThing!.durationMax,
      needs: needs ?? savedThing!.needs,
      startDate: startDate,
      finishDate: frequency?.finishDate,
      weeklySchedule: weeklySchedule ?? savedThing!.weeklySchedule,
      repetitions: frequency?.repetitions ?? savedThing!.repetitions,
      repetitionsUnit: frequency?.repetitionsUnit ?? savedThing!.repetitionsUnit,
      wait: frequency?.wait ?? savedThing!.wait,
      waitUnit: frequency?.waitUnit ?? savedThing!.waitUnit,
    );

    // Completion and deletion should never be removed in the rejection page. Feature not supported. It can only be added a completion or deletion date.
    if ((isDeleted ?? false) && !newThing.temporallyOrFullyFinished()) newThing = newThing.copyWith(deletionDate: DateTime.now());
    if ((isFinished ?? false) && !newThing.temporallyOrFullyFinished()) newThing = newThing.copyWith(completionDates: [...newThing.completionDates, DateTime.now()]);

    return newThing;
  }

  /// Mostly used to enable the click on "save buttons", for example, to determining if the floating action button (FAB) should be visible or not
  bool get allowSave => canBeSaved && hasModifications;

  /// Validation, Checks if a base thing exists and if the data to be saved is valid
  bool get canBeSaved {
    return savedThing != null && savedRequiredDependencies != null;
  }

  /// Check if anything has been modified since the last save
  bool get hasModifications {
    // This condition won't work perfectly if the user is accessing the screen using only the group/thing ids (without a ThingFS object).
    // If so, it will be interpreted as the thing having modifications, even if the user didn't change anything.
    ThingFS? newThing = getUpdatedThing();
    if (newThing == null) return false;

    if (savedRequiredDependencies == null) return false;
    Set<DependencyFS> finalDependenciesBidirectional = requiredDependencies ?? {};
    bool dependenciesHaveBeenModified =
        (finalDependenciesBidirectional.length != savedRequiredDependencies!.length) || (finalDependenciesBidirectional.any((dep) => !savedRequiredDependencies!.contains(dep))) || (savedRequiredDependencies!.any((dep) => !finalDependenciesBidirectional.contains(dep)));

    return savedThing != newThing || dependenciesHaveBeenModified;
  }

  bool get _willBeDeleted => (isDeleted ?? false) && !savedThing!.temporallyOrFullyFinished();

  void _deleteWarning() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(localizedText(context).warning),
        content: Text(localizedText(context).deleteWarning(savedThing?.nameFormatted ?? localizedText(context).thing(1))),
        actions: [
          TextButton(
            onPressed: () => AppRouter().maybePop(),
            child: Text(localizedText(context).cancel),
          ),
          FilledButton(
            onPressed: () {
              if ((savedRequiredDependencies ?? {}).isNotEmpty || (requiredDependencies ?? {}).isNotEmpty) {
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
                              onPressed: () => _delete(),
                              child: Text(localizedText(context).understood),
                            ),
                          ],
                        ));
              } else {
                _delete();
              }
            },
            child: Text(localizedText(context).delete),
          ),
        ],
      ),
    );
  }

  /// Soft deletes the thing and pops the page
  void _delete() {
    ThingRepository().deleteSoftSwitch(thing: savedThing!, forceDeleted: true);
    AppRouter().popUntilPoppedRouteWithName(RejectionRoute.name);
  }

  void _rejectThing({required BuildContext context, required ThingRef thingReference, rejectingWithoutModificationsWarning = true}) {
    if (_willBeDeleted) return;

    bool wasModified = hasModifications;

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
                  _rejectThing(context: context, thingReference: ThingRef(thingId: widget.thingId, groupId: widget.groupId), rejectingWithoutModificationsWarning: false);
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
}
