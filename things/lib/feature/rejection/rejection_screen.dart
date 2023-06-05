import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "package:things/custom_widgets/library.dart";
import "package:things/feature/date/date_editor.dart";
import "package:things/feature/dependency/dependencies_editor.dart";
import "package:things/feature/dependency/model/dependency_fs.dart";
import "package:things/feature/priority/priority_editor.dart";
import "package:things/feature/thing/status_editor.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/feature/thing/model/thing_reference.dart";
import "package:things/feature/user/model/user_fs.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/router/app_router.gr.dart";
import "package:things/theme/theme_custom.dart";
import "package:things/feature/auth/logged_user_provider.dart";
import "package:things/feature/duration/duration_editor.dart";
import "package:things/flutter_essentials/library.dart";

// enum Reason { location, collaborator, dependency, lackOfTime, schedule, priority, delete, completed, other }

@RoutePage()
class RejectionScreen extends StatefulWidget {
  const RejectionScreen({@PathParam("thingId") required this.thingId, @PathParam("groupId") required this.groupId, this.thing, this.requiredDependencies, Key? key}) : super(key: key);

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
  double? priority;
  Duration? durationMin, durationMax, userSessionDuration;
  bool? isCompleted, isDeleted;
  DateTime? startDate;

  // PAGE CONFIGURATION VARIABLES
  bool saving = false;
  final DateTime timeOfLoadingScreen = DateTime.now();

  @override
  void initState() {
    super.initState();

    userSessionDuration = LoggedUserProvider.instance.user.sessionDuration;

    // Load resources
    FlutterShortcuts.ensureResourceLoaded<ThingFS?>(
      resourceOriginal: widget.thing,
      loadFunction: () => ThingFS.thingFuture(thingReference: ThingRef(groupId: widget.groupId, thingId: widget.thingId)),
      onceLoaded: (thingLoaded) {
        setState(() {
          savedThing = thingLoaded!;
          priority = savedThing?.priority;
          startDate = savedThing?.startDate;
          durationMin = savedThing?.durationMin;
          durationMax = savedThing?.durationMax;
          isCompleted = savedThing?.completionDate != null;
          isDeleted = savedThing?.deletionDate != null;
          Debug.logSuccessDownload("Thing loaded: ${savedThing?.id}");
        });
      },
    ).then((_) {
      FlutterShortcuts.ensureResourceLoaded<Set<DependencyFS>>(
        resourceOriginal: widget.requiredDependencies?.toSet(),
        loadFunction: () => DependencyFS.dependenciesOfThingFuture(thingRef: savedThing!.asRef()),
        onceLoaded: (dependenciesLoaded) => setState(() {
          requiredDependencies = DependencyFS.getRequiredDependenciesOf(dependenciesBidirectional: dependenciesLoaded ?? {}, thingId: savedThing!.id);
          savedRequiredDependencies = requiredDependencies ?? {};
          Debug.logSuccessDownload("Loaded requirements (dependencies) of thing: ${savedRequiredDependencies?.length ?? -1} ");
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
                  children: [
                    (saving) ? const LoadingSpinnerIndicator(small: true) : const Icon(Icons.autorenew_rounded),
                    if (saving) const Gap.horizontal(),
                    Text("  ${localizedText(context).reject} ")
                  ], // Spaces for proper positioning of icon-text inside the button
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
                          onPressed: () => context.router.replace(TrashRoute()),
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
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                TitleOfCard(title: localizedText(context).thing(1)),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: ThemeCustom.spaceHorizontal),
                                  child: ShimmerEffect.lines(enabled: savedThing == null, lines: 2, child: Text(savedThing?.nameFormatted ?? "")),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const Gap.vertical(),
                        TitleSection(localizedText(context).dependency(1), padded: true),
                        Column(children: [
                          const Gap.horizontal(),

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
                            image: Image.asset("assets/images/list.png"),
                            title: localizedText(context).thingDependencyRejectionTitle,
                            explanation: localizedText(context).thingDependencyRejectionExplanation,
                          ),

//// --- end --- ////

                          const Gap.horizontal(),
                        ]),
                        TitleSection(localizedText(context).time, padded: true),
                        Column(children: [
                          const Gap.horizontal(),

//// SESSION DURATION ////

                          DataWidget.inRejection(
                            context,
                            editor: DurationEditor(
                              initialValue: userSessionDuration,
                              emptySelectionAllowed: userSessionDuration == null,
                              onUpdate: (Duration? newMin, Duration? newMax) {
                                if (newMin != null || newMax != null) {
                                  int thingDuration = 0;
                                  if (newMax == null) {
                                    thingDuration = DurationEditor.maxDurations.length - 1;
                                  } else {
                                    for (int i = 0; i < DurationEditor.maxDurations.length; i++) {
                                      if (newMax.inMinutes >= (DurationEditor.maxDurations[i] ?? double.infinity)) {
                                        thingDuration = i;
                                      } else {
                                        break;
                                      }
                                    }
                                    thingDuration = (thingDuration + 1).clamp(0, DurationEditor.maxDurations.length - 1);
                                  }

                                  setState(() {
                                    durationMin = Duration(minutes: DurationEditor.minDurations[thingDuration]);
                                    int? thingMax = DurationEditor.maxDurations[thingDuration];
                                    durationMax = thingMax == null ? null : Duration(minutes: thingMax);

                                    // Arbitrary. In case the user selects that has > 1:30h, how much time should it really have? --> Maybe should be a configuration in settings
                                    Duration speculatedMax = newMax ?? const Duration(hours: 3);
                                    UserFS user = LoggedUserProvider.instance.user;
                                    if (UserFS.getRemainingSessionTime(user: user) > speculatedMax) {
                                      userSessionDuration = speculatedMax;
                                    } else {
                                      userSessionDuration = user.sessionDuration;
                                    }
                                  });
                                } else {
                                  setState(() {
                                    userSessionDuration = LoggedUserProvider.instance.user.sessionDuration;
                                    durationMin = savedThing?.durationMin;
                                    durationMax = savedThing?.durationMax;
                                  });
                                }
                              },
                            ),
                            title: localizedText(context).thingTimeRejectionTitle,
                            explanation: localizedText(context).thingTimeRejectionExplanation,
                            image: Image.asset("assets/images/hourglass.png"),
                            selectedText: localizedText(context).thingTimeRejectionSelected,
                          ),

//// --- end --- ////

//// START DATE ////

                          DataWidget.inRejection(
                            context,
                            editor: DateEditor(
                              initialValue: startDate,
                              onUpdate: (newValue) => setState(() => startDate = newValue),
                            ),
                            image: Image.asset("assets/images/hourglass.png"),
                            title: "Can't be done yet",
                            explanation: "The Thing can not be done yet, set a date",
                          ),

//// --- end --- ////

                          const Gap.horizontal(),
                        ]),
                        TitleSection(localizedText(context).propertiesOfSomethingSomething(localizedText(context).thing(1)), padded: true),
                        Column(children: [
                          const Gap.horizontal(),

//// PRIORITY ////

                          DataWidget.inRejection(
                            context,
                            editor: PriorityEditor(
                              initialValue: priority,
                              onUpdate: (newValue) => setState(() => priority = newValue),
                            ),
                            image: Image.asset("assets/images/bring.png"),
                            title: localizedText(context).thingPriorityRejectionTitle,
                            explanation: localizedText(context).thingPriorityRejectionExplanation,
                          ),

//// --- end --- ////

//// STATUS (complete, delete, ...) ////

                          DataWidget.inRejection(
                            context,
                            editor: StatusEditor(
                              initialValue: isDeleted ?? false
                                  ? Status.delete
                                  : isCompleted ?? false
                                      ? Status.complete
                                      : null,
                              disableCompleteOption: savedThing?.completionDate != null,
                              disableDeleteOption: savedThing?.deletionDate != null,
                              allowDeselectComplete: savedThing?.completionDate == null,
                              allowDeselectDelete: savedThing?.deletionDate == null,
                              onUpdate: (newValue) => setState(() {
                                isDeleted = newValue == Status.delete;
                                isCompleted = newValue == Status.complete;
                              }),
                            ),
                            image: Image.asset("assets/images/delete.png"),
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
    Debug.logWarning(!canBeSaved, "Thing data is invalid, can not be saved.");
    Debug.logWarning(!hasModifications, "Thing has not been modified, no need to save.");

    setState(() {
      saving = true;
    });

    if (userSessionDuration != LoggedUserProvider.instance.user.sessionDuration) UserFS.updateSessionDuration(newSessionDuration: userSessionDuration!);

    ThingFS newThing = getUpdatedThing()!;
    if (newThing != savedThing) {
      //AVOID OVERRIDING the full THING with ThingFS.overrideData(thing: newThing)
      if ((durationMin != null || durationMax != null) && (durationMin != savedThing!.durationMin || durationMax != savedThing!.durationMax)) {
        ThingFS.durationChange(
          thingReference: savedThing!.asRef(),
          durationMin: durationMin,
          durationMax: durationMax,
        );
      }
      if ((isCompleted ?? false) && savedThing!.completionDate == null) ThingFS.completed(thing: savedThing!, forceCompletedStateTo: true);
      if (startDate != savedThing!.startDate) ThingFS.startDateChange(thingReference: savedThing!.asRef(), startDate: startDate);
      if (priority != null && priority != savedThing!.priority) ThingFS.priorityChange(thingReference: savedThing!.asRef(), priority: priority!);
    }

    Set<DependencyFS> requiredDependenciesToSave = requiredDependencies ?? {};
    Set<DependencyFS> dependenciesBidirectionalInDatabase = await DependencyFS.dependenciesOfThingFuture(thingRef: savedThing!.asRef());
    Set<DependencyFS> dependenciesRequiredInDatabase = DependencyFS.getRequiredDependenciesOf(dependenciesBidirectional: dependenciesBidirectionalInDatabase, thingId: widget.thingId);
    Set<DependencyFS> removedDependencies = dependenciesRequiredInDatabase.where((element) => !requiredDependenciesToSave.contains(element)).toSet();

    if (requiredDependenciesToSave.any((dep) => !savedRequiredDependencies!.contains(dep))) {
      DependencyFS.overrideMany(dependencies: requiredDependenciesToSave);
    }
    DependencyFS.deleteMany(dependencies: removedDependencies);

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
      priority: priority!,
      durationMin: durationMin,
      durationMax: durationMax,
      startDate: startDate,
    );

    // Completion and deletion should never be removed in the rejection page. Feature not supported. It can only be added a completion or deletion date.
    if ((isDeleted ?? false) && newThing.completionDate == null) newThing = newThing.copyWith(deletionDate: DateTime.now());
    if ((isCompleted ?? false) && newThing.completionDate == null) newThing = newThing.copyWith(completionDate: DateTime.now());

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
    bool dependenciesHaveBeenModified = (finalDependenciesBidirectional.length != savedRequiredDependencies!.length) ||
        (finalDependenciesBidirectional.any((dep) => !savedRequiredDependencies!.contains(dep))) ||
        (savedRequiredDependencies!.any((dep) => !finalDependenciesBidirectional.contains(dep)));

    UserFS user = LoggedUserProvider.instance.user;
    bool userSessionDurationUpdated = userSessionDuration != user.sessionDuration && (user.sessionStart?.isBefore(timeOfLoadingScreen) ?? true);

    return savedThing != newThing || dependenciesHaveBeenModified || userSessionDurationUpdated;
  }

  bool get _willBeDeleted => (isDeleted ?? false) && savedThing!.completionDate == null;

  void _deleteWarning() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(localizedText(context).warning),
        content: Text(localizedText(context).deleteWarning(savedThing?.nameFormatted ?? localizedText(context).thing(1))),
        actions: [
          TextButton(
            onPressed: () => context.router.pop(),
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
                              onPressed: () => context.router.pop(),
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
    ThingFS.deleteSoftSwitch(thing: savedThing!, forceDeleted: true);
    context.router.popUntilPoppedRouteWithName(RejectionRoute.name);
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
                onPressed: () => context.router.pop(),
                child: Text(localizedText(context).cancel),
              ),
              TextButton(
                onPressed: () {
                  // context.router.pop();
                  _rejectThing(context: context, thingReference: ThingRef(thingId: widget.thingId, groupId: widget.groupId), rejectingWithoutModificationsWarning: false);
                },
                child: Text(localizedText(context).reject),
              ),
            ],
          ),
        );
      } else {
        ThingFS.reject(thingReference: thingReference);
        if (LoggedUserProvider.instance.user.activeThing == thingReference.thingId) {
          UserFS.updateActiveThing(newThing: null, removeActiveThingIfEqualsGivenThing: false);
        }
        context.router.popUntilPoppedRouteWithName(RejectionRoute.name);
      }
    });
  }
}

//=========// OLD //=========// Kept for reference
//
//   /// Handles the rejection logic depending on the reason
//   Future<void> updateThing(Reason reason, ThingFS thingRejection) async {
//     Debug.log("Initiating rejection of thing with reason: $reason");
//
//     // First, update the properties of the thing
//     switch (reason) {
//       /// LOCATION
//       case Reason.location:
//         // Not done: Handle this case. Do what is said in the explanation (used in RejectionReasonCard) for this case
//         rejectThing(thingId: thingRejection.id!, groupId: thingRejection.groupId, reason: reason, context: context);
//         break;
//
//       /// COLLABORATOR
//       case Reason.collaborator:
//         showDialog(
//             context: context,
//             builder: (BuildContext context) {
//               return AlertDialog(
//                 content: FutureBuilder<List<UserFS>>(
//                     future: UserFS.membersOfGroupFuture(groupId: thingRejection.groupId),
//                     builder: (context, snapshotUsers) {
//                       if (snapshotUsers.data == null && snapshotUsers.connectionState != ConnectionState.done) {
//                         return const Center(child: LoadingSpinnerIndicator(text: "Loading group members"));
//                       }
//                       // return OldSearcher(
//                       //   excludedFromSearch: {LoggedUserProvider.instance.user.id ?? ""},
//                       //   alreadySelectedUsers: snapshotUsers.data?.toSet() ?? {},
//                       //   onSave: (finalSelectedUsers) async {
//                       //     GroupFS.updateMembers(groupId: thingRejection.groupId, newMembers: finalSelectedUsers.map((e) => e.id!));
//                       //     await context.router.pop(); // Pop the dialog
//                       //     rejectThing(thingId: thingRejection.id!, groupId: thingRejection.groupId, reason: reason, context: context);
//                       //   },
//                       // );
//                       return const SizedBox.shrink();
//                     }),
//               );
//             });
//         break;
//
//       /// DEPENDENCY
//       case Reason.dependency:
//         showDialog(
//             context: context,
//             builder: (BuildContext context) {
//               return AlertDialog(
//                 content: FutureBuilder<List<DependencyFS>>(
//                     future: DependencyFS.dependenciesOfThingFuture(thingId: thingRejection.id),
//                     builder: (context, snapshotDependencies) {
//                       List<DependencyFS> allDependencies = snapshotDependencies.data ?? [];
//                       if (snapshotDependencies.data == null && snapshotDependencies.connectionState != ConnectionState.done) {
//                         return const Text("Loading dependencies by rejection system...");
//                       }
//                       List<DependencyFS> requiredDependencies = (allDependencies).where((element) => element.required.thingId != thingRejection.id).toList();
//                       return FutureBuilder<List<ThingFS>>(
//                           future: ThingFS.thingsFuture(
//                             thingReferences: requiredDependencies.map((e) => e.required).toList(),
//                           ),
//                           builder: (context, snapshotThings) {
//                             if (snapshotThings.connectionState != ConnectionState.done && !snapshotThings.hasData) {
//                               return const Text("Loading things in dependencies... ");
//                             }
//                             return ThingsSelector(
//                               groupOfSearch: thingRejection.groupId,
//                               excludeFromResults: {thingRejection.id!},
//                               initialValue: requiredDependencies.map((e) => e.required).toSet(),
//                               onUpdate: (Set<ThingFS> finalSelectedThings) async {
//                                 // GroupFS.updateMembers(groupId: widget.thingRejection.groupId, newMembers: finalSelectedUsers);
//                                 List<DependencyFS> finalSelectedDependencies = finalSelectedThings.map((ThingFS e) {
//                                   return DependencyFS(
//                                     dependent: ThingRef(thingId: thingRejection.id!, groupId: thingRejection.groupId),
//                                     required: ThingRef(thingId: e.id!, groupId: e.groupId),
//                                   );
//                                 }).toList();
//                                 DependencyFS.deleteMany(dependencies: requiredDependencies);
//                                 DependencyFS.overrideMany(dependencies: finalSelectedDependencies);
//                                 await context.router.pop(); // Pop the dialog
//                                 rejectThing(thingId: thingRejection.id!, groupId: thingRejection.groupId, reason: reason, context: context);
//                               },
//                             );
//                           });
//                     }),
//               );
//             });
//         break;
//
//       /// LACK OF TIME
//       case Reason.lackOfTime:
//         // ignore: unused_local_variable
//         Duration userOriginalSessionRemainingTime = UserFS.getRemainingSessionTime(user: LoggedUserProvider.instance.user);
//         showDialog(
//             context: context,
//             builder: (BuildContext context) {
//               // return AlertDialog(
//               //   content: OldDurationSelector(
//               //     title: "How much time do you have?",
//               //     initialMinDuration: null,
//               //     initialMaxDuration:
//               //         userOriginalSessionRemainingTime.inMinutes <= 0 ? Duration(minutes: DurationEditor.maxDurations[DurationEditor.maxDurations.length - 1]) : userOriginalSessionRemainingTime,
//               //     onSave: (newMin, newMax) async {
//               //       int thingDuration = 0; // convulated to DurationPicker.maxDuration[thingDuration] and DurationPicker.minDuration[thingDuration]
//               //       for (int i = 0; i < DurationEditor.maxDurations.length; i++) {
//               //         if (newMax.inMinutes >= DurationEditor.maxDurations[i]) {
//               //           thingDuration = i;
//               //         } else {
//               //           break;
//               //         }
//               //       }
//               //       thingDuration = (thingDuration + 1).clamp(0, DurationEditor.maxDurations.length - 1);
//               //       UserFS.updateSessionDuration(newSessionDuration: newMax);
//               //       ThingFS.durationChange(
//               //         thingId: thingRejection.id!,
//               //         groupId: thingRejection.groupId,
//               //         durationMin: Duration(minutes: DurationEditor.minDurations[thingDuration]),
//               //         durationMax: Duration(minutes: DurationEditor.maxDurations[thingDuration]),
//               //       );
//               //       await context.router.pop(); // Pop the dialog
//               //       rejectThing(thingId: thingRejection.id!, groupId: thingRejection.groupId, reason: reason, context: context);
//               //     },
//               //   ),
//               // );
//               return const SizedBox.shrink();
//             });
//         break;
//
//       /// SCHEDULE
//       case Reason.schedule:
//         // Not done: Handle this case. Do what is said in the explanation (used in RejectionReasonCard) for this case
//         rejectThing(thingId: thingRejection.id!, groupId: thingRejection.groupId, reason: reason, context: context);
//         break;
//
//       /// PRIORITY
//       case Reason.priority:
//         showDialog(
//             context: context,
//             builder: (BuildContext context) {
//               // return AlertDialog(
//               //   content: OldPrioritySelector(
//               //     initialValue: thingRejection.priority,
//               //     onSave: (value) async {
//               //       ThingFS.overrideData(thing: thingRejection.copyWith(priority: value));
//               //       await context.router.pop(); // Pop the dialog
//               //       rejectThing(thingId: thingRejection.id!, groupId: thingRejection.groupId, reason: reason, context: context);
//               //     },
//               //   ),
//               // );
//               return const SizedBox.shrink();
//             });
//         break;
//
//       /// DELETE
//       case Reason.delete:
//         // FlutterShortcuts.showSimpleAlertDialog(context, 'Do you want to delete the Thing "${thingRejection.name}"?', actions: {
//         //   "Cancel": null,
//         //   "Ok": () => ThingFS.deleteSoftSwitch(thing: thingRejection, forceDeleted: true),
//         // });
//         rejectThing(thingId: thingRejection.id!, groupId: thingRejection.groupId, reason: reason, context: context);
//         break;
//
//       /// COMPLETED
//       case Reason.completed:
//         ThingFS.completed(thing: thingRejection, forceCompletedStateTo: true);
//         rejectThing(thingId: thingRejection.id!, groupId: thingRejection.groupId, reason: reason, context: context);
//         break;
//
//       /// OTHER
//       case Reason.other:
//         // Not done: Handle this case. Do what is said in the explanation (used in RejectionReasonCard) for this case
//         rejectThing(thingId: thingRejection.id!, groupId: thingRejection.groupId, reason: reason, context: context);
//         break;
//
//       /// Unknown
//       default:
//         Debug.logError("Unknown reason to reject a Thing: $reason");
//         break;
//     }
//   }
// }
