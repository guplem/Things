import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "package:things/custom_widgets/library.dart";
import "package:things/data_widget.dart";
import "package:things/feature/dependency/dependencies_editor.dart";
import "package:things/feature/dependency/model/dependency_fs.dart";
import "package:things/feature/group/model/group_fs.dart";
import "package:things/feature/priority/priority_editor.dart";
import "package:things/feature/thing/status_editor.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/feature/thing/model/thing_reference.dart";
import "package:things/feature/thing/things_selection_editor.dart";
import "package:things/feature/user/model/user_fs.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/router/app_router.gr.dart";
import "package:things/theme/theme.dart";
import "package:things/feature/auth/logged_user_provider.dart";
import "package:things/feature/duration/duration_editor.dart";
import "package:things/feature/rejection/rejection_reason.dart";
import "package:things/feature/duration/old_duration_selector.dart";
import "package:things/feature/priority/old_priority_selector.dart";
import "package:things/feature/user/users_selection_editor.dart";
import "package:things/flutter_essentials/library.dart";

enum Reason { location, collaborator, dependency, lackOfTime, schedule, priority, delete, completed, other }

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

  //Duration? savedUserSessionDuration; // Not requried since the data is obtained from the provider

  //ALL THE VALUES OF THE THING THAT WILL BE EDITED AND LATER, SAVED:
  List<DependencyFS>? requiredDependencies; // Things this thing *requires* (depends) upon to be able to be completed (other thing is required)
  double? priority;
  Duration? durationMin, durationMax, userSessionDuration;
  bool? isCompleted, isDeleted;

  // PAGE CONFIGURATION VARIABLES
  bool saving = false;
  final DateTime timeOfLoadingScreen = DateTime.now();
  Duration userSessionRemainingTime = UserFS.getRemainingSessionTime(user: LoggedUserProvider.instance.user);

  @override
  void initState() {
    super.initState();

    userSessionDuration = LoggedUserProvider.instance.user.sessionDuration;

    // Load resources
    FlutterShortcuts.ensureResourceLoaded<ThingFS?>(
      resourceOriginal: widget.thing,
      loadFunction: () => ThingFS.thingFuture(thingId: widget.thingId, groupId: widget.groupId),
      onceLoaded: (thingLoaded) {
        setState(() {
          savedThing = thingLoaded!;
          priority = savedThing?.priority;
          durationMin = savedThing?.durationMin;
          durationMax = savedThing?.durationMax;
          isCompleted = savedThing?.completionDate != null;
          isDeleted = savedThing?.deletionDate != null;
          Debug.logSuccessDownload("Thing loaded: ${savedThing?.id}");
        });
      },
    ).then((_) {
      FlutterShortcuts.ensureResourceLoaded<List<DependencyFS>>(
        resourceOriginal: widget.requiredDependencies?.toList(),
        loadFunction: () => DependencyFS.dependenciesOfThingFuture(thingId: savedThing!.id),
        onceLoaded: (dependenciesLoaded) => setState(() {
          requiredDependencies = DependencyFS.getRequiredDependenciesOf(dependenciesBidirectional: dependenciesLoaded ?? [], thingId: savedThing!.id);
          savedRequiredDependencies = requiredDependencies?.toSet() ?? {};
          Debug.logSuccessDownload("Loaded requirements (dependencies) of thing: ${savedRequiredDependencies?.length ?? -1} ");
        }),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () {
        if (savedThing != null && hasModifications && !saving) {
          return showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: Text(localizedText(context).saveChanges),
              content: Text(localizedText(context).saveChangesExitWarning),
              actions: [
                TextButton(
                  onPressed: () => context.router.pop(),
                  child: Text(localizedText(context).exitWithoutSaving),
                ),
                FilledButton(
                  onPressed: !allowSave
                      ? null
                      : () {
                          _save();
                          context.router.popUntilPoppedRouteWithName(HubRoute.name);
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
        pageTitle: localizedText(context).reject,
        appBar: AppBar(title: Text(localizedText(context).reject)),
        floatingActionButton: FloatingButtonVisibility(
          visible: allowSave,
          child: FloatingActionButton.extended(
            enableFeedback: !saving,
            onPressed: saving ? null : () => _save(),
            tooltip: localizedText(context).reject + localizedText(context).thing(1),
            label: Row(
              children: [
                (saving || !allowSave) ? const LoadingSpinnerIndicator(small: true) : const Icon(Icons.save_rounded),
                if (saving) const Gap.horizontal(),
                Text("  ${localizedText(context).save} ")
              ], // Spaces for proper positioning of icon-text inside the button
            ),
          ),
        ),
        body: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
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
                      onPressed: () => context.router.replace(const TrashRoute()),
                    )
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Gap.vertical(),
                    TitleSection(localizedText(context).dependency(1), padded: true),
                    Column(children: [
                      const Gap.horizontal(),
                      DataWidget.inRejection(
                        context,
                        editor: DependenciesEditor(
                          manages: DependencyManagement.required,
                          thingId: savedThing?.id,
                          groupId: savedThing?.groupId,
                          dependencies: requiredDependencies,
                          onUpdate: (newValue) => setState(() => requiredDependencies = newValue),
                        ),
                        image: Image.asset("assets/images/list.png"),
                        title: "Another Thing must be completed before", // Localize
                        explanation: "Add a requirement for this Thing", // Localize
                      ),
                      DataWidget.inRejection(
                        context,
                        //editor: MembersEditor(), // TODO: Replaced by dummy: DurationEditor
                        editor: DurationEditor(initialValueMin: null, initialValueMax: null, onUpdate: (_, __) => setState(() {})),
                        image: Image.asset("assets/images/friends.png"),
                        title: "Somebody else is required",
                        // Localize
                        explanation: "Add a member to this Thing's group",
                        // Localize
                        selectedText: "Set the group members", // Localize
                      ),
                      const Gap.horizontal(),
                    ]),
                    const TitleSection("Time", padded: true),
                    // Localize
                    Column(children: [
                      const Gap.horizontal(),
                      DataWidget.inRejection(
                        context,
                        editor: DurationEditor(
                          initialValueMin: null,
                          initialValueMax: userSessionRemainingTime.inMinutes <= 0 ? Duration(minutes: DurationEditor.maxDurations[DurationEditor.maxDurations.length - 1]) : userSessionRemainingTime,
                          onUpdate: (Duration newMin, Duration newMax) {
                            {
                              int thingDuration = 0;
                              for (int i = 0; i < DurationEditor.maxDurations.length; i++) {
                                if (newMax.inMinutes >= DurationEditor.maxDurations[i]) {
                                  thingDuration = i;
                                } else {
                                  break;
                                }
                              }
                              thingDuration = (thingDuration + 1).clamp(0, DurationEditor.maxDurations.length - 1);
                              setState(() {
                                userSessionDuration = newMax;
                                durationMin = Duration(minutes: DurationEditor.minDurations[thingDuration]);
                                durationMax = Duration(minutes: DurationEditor.maxDurations[thingDuration]);
                              });
                              // await context.router.pop(); // Pop the dialog
                              // rejectThing(thingId: thingRejection.id!, groupId: thingRejection.groupId, reason: reason, context: context);
                            }
                          },
                        ),
                        // onButtonPressed: thing == null ? null : () => updateThing(Reason.lackOfTime, thing!),
                        explanation: "Select the time that you have available right now",
                        // Localize
                        title: "Not enough time",
                        // Localize
                        image: Image.asset("assets/images/hourglass.png"),
                        selectedText: "How much time do you have?",
                        // Localize
                      ),
                      const Gap.horizontal(),
                    ]),
                    const TitleSection("Thing Properties", padded: true),
                    // Localize
                    Column(children: [
                      const Gap.horizontal(),
                      DataWidget.inRejection(
                        context,
                        editor: PriorityEditor(
                          initialValue: priority,
                          onUpdate: (newValue) => setState(() => priority = newValue),
                        ),
                        image: Image.asset("assets/images/bring.png"),
                        title: "Not a priority", // Localize
                        explanation: "Set the priority level for this Thing", // Localize
                      ),
                      DataWidget.inRejection(
                        context,
                        editor: StatusEditor(
                          initialStatus: null,
                          onUpdate: (newValue) => setState(() {
                            isDeleted = newValue == ThingStatus.delete;
                            isCompleted = newValue == ThingStatus.complete;
                          }),
                        ),
                        image: Image.asset("assets/images/delete.png"),
                        title: "This Thing is no longer required", // Localize
                        explanation: "Mark this things as completed or delete it", // Localize
                      ),
                      const Gap.horizontal(),
                    ]),
                    const SizedBox(
                      height: ThemeCustom.spaceVertical,
                    ),
                    Align(
                      alignment: Alignment.center,
                      //padding: CustomTheme.spaceHorizontal,
                      child: TextButton(
                        onPressed: savedThing == null ? null : () => updateThing(Reason.other, savedThing!),
                        child: const Text("Other"), // Localize
                      ),
                    ),
                    const SizedBox(
                      height: ThemeCustom.spaceVertical,
                    ),
                  ],
                ),
        ),
      ),
    );
  }

// ----------------------------------- //
// -------------- LOGIC -------------- //
// ----------------------------------- //

  /// Saves the thing with the modifications to the database
  Future<void> _save() async {
    if (!canBeSaved) {
      Debug.logWarning("Thing data is invalid, can not be saved.");
      return;
    }
    if (!hasModifications) {
      Debug.logWarning("Thing has not been modified, no need to save.");
      return;
    }

    setState(() {
      saving = true;
    });

    if (userSessionDuration != null) UserFS.updateSessionDuration(newSessionDuration: userSessionDuration!);

    ThingFS newThing = getUpdatedThing()!;
    if (newThing != savedThing) {
      //AVOID OVERRIDING THE FULL THING: ThingFS.overrideData(thing: newThing);
      if (durationMin != null && durationMax != null && (durationMin != savedThing!.durationMin || durationMin != savedThing!.durationMin)) {
        ThingFS.durationChange(
          thingId: savedThing!.id!,
          groupId: savedThing!.groupId,
          durationMin: durationMin!,
          durationMax: durationMax!,
        );
      }
      if ((isCompleted ?? false) && savedThing!.completionDate == null) ThingFS.completed(thing: savedThing!, forceCompletedStateTo: true);
    }

    List<DependencyFS> requiredDependenciesToSave = requiredDependencies ?? [];
    List<DependencyFS> dependenciesBidirectionalInDatabase = await DependencyFS.dependenciesOfThingFuture(thingId: savedThing!.id);
    List<DependencyFS> dependenciesRequiredInDatabase = DependencyFS.getRequiredDependenciesOf(dependenciesBidirectional: dependenciesBidirectionalInDatabase, thingId: widget.thingId);
    List<DependencyFS> removedDependencies = dependenciesRequiredInDatabase.where((element) => !requiredDependenciesToSave.contains(element)).toList();

    if (requiredDependenciesToSave.any((dep) => !savedRequiredDependencies!.contains(dep))) {
      DependencyFS.overrideMany(dependencies: requiredDependenciesToSave);
    }
    DependencyFS.deleteMany(dependencies: removedDependencies);

    if ((isDeleted ?? false) && savedThing!.completionDate == null) _deleteWarning();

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
      durationMin: durationMin!,
      durationMax: durationMax!,
    );

    // Completion and deletion should never be removed in the rejection page. Feature not supported. It can only be added a completion or deletion date.
    if ((isDeleted ?? false) && newThing.completionDate == null) newThing = newThing.copyWith(deletionDate: DateTime.now());
    if ((isCompleted ?? false) && newThing.completionDate == null) newThing = newThing.copyWith(completionDate: DateTime.now());

    Debug.logDev("Is deleted = $isDeleted, Is Completed = $isCompleted", maxStackTraceRows: 0);
    Debug.logDev("${newThing.toJson().toString()}", maxStackTraceRows: 5);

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

    List<DependencyFS> finalDependenciesBidirectional = requiredDependencies ?? [];

    bool dependenciesHaveBeenModified = (savedRequiredDependencies == null) ||
        (finalDependenciesBidirectional.length != savedRequiredDependencies?.length) ||
        (finalDependenciesBidirectional.any((dep) => !savedRequiredDependencies!.contains(dep))) ||
        (savedRequiredDependencies!.any((dep) => !finalDependenciesBidirectional.contains(dep)));

    UserFS user = LoggedUserProvider.instance.user;
    bool userSessionDurationUpdated = userSessionDuration != user.sessionDuration && (user.sessionStart?.difference(timeOfLoadingScreen).inSeconds ?? -1) < 0;
    return savedThing != newThing || dependenciesHaveBeenModified || userSessionDurationUpdated;
  }

  void _deleteWarning() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(localizedText(context).warning),
        content: Text(localizedText(context).deleteWarning(savedThing?.name ?? savedThing?.description ?? localizedText(context).thing(1))),
        actions: [
          TextButton(
            onPressed: () => context.router.pop(),
            child: Text(localizedText(context).cancel),
          ),
          FilledButton(
            onPressed: () {
              if ((savedRequiredDependencies ?? {}).isNotEmpty || (requiredDependencies ?? []).isNotEmpty) {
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
  void _delete(){
    ThingFS.deleteSoftSwitch(thing: savedThing!, forceDeleted: true);
    context.router.popUntilPoppedRouteWithName(RejectionRoute.name);
  }

//=========// OLD //=========// TODO: should be deleted

  /// Handles the rejection logic depending on the reason
  Future<void> updateThing(Reason reason, ThingFS thingRejection) async {
    Debug.log("Initiating rejection of thing with reason: $reason");

    // First, update the properties of the thing
    switch (reason) {
      /// LOCATION
      case Reason.location:
        // TODO: Handle this case. Do what is said in the explanation (used in RejectionReasonCard) for this case
        rejectThing(thingId: thingRejection.id!, groupId: thingRejection.groupId, reason: reason, context: context);
        break;

      /// COLLABORATOR
      case Reason.collaborator:
        showDialog(
            context: context,
            builder: (BuildContext context) {
              return AlertDialog(
                content: FutureBuilder<List<UserFS>>(
                    future: UserFS.membersOfGroupFuture(groupId: thingRejection.groupId),
                    builder: (context, snapshotUsers) {
                      if (snapshotUsers.data == null && snapshotUsers.connectionState != ConnectionState.done) {
                        return const Center(child: LoadingSpinnerIndicator(text: "Loading group members"));
                      }
                      return UsersSelectionEditor(
                        excludedFromSearch: [LoggedUserProvider.instance.user.id ?? ""],
                        alreadySelectedUsers: snapshotUsers.data ?? [],
                        onSave: (finalSelectedUsers) async {
                          GroupFS.updateMembers(groupId: thingRejection.groupId, newMembers: finalSelectedUsers.map((e) => e.id!));
                          await context.router.pop(); // Pop the dialog
                          rejectThing(thingId: thingRejection.id!, groupId: thingRejection.groupId, reason: reason, context: context);
                        },
                      );
                    }),
              );
            });
        break;

      /// DEPENDENCY
      case Reason.dependency:
        showDialog(
            context: context,
            builder: (BuildContext context) {
              return AlertDialog(
                content: FutureBuilder<List<DependencyFS>>(
                    future: DependencyFS.dependenciesOfThingFuture(thingId: thingRejection.id),
                    builder: (context, snapshotDependencies) {
                      List<DependencyFS> allDependencies = snapshotDependencies.data ?? [];
                      if (snapshotDependencies.data == null && snapshotDependencies.connectionState != ConnectionState.done) {
                        return const Text("Loading dependencies by rejection system...");
                      }
                      List<DependencyFS> requiredDependencies = (allDependencies).where((element) => element.required.thingId != thingRejection.id).toList();
                      return FutureBuilder<List<ThingFS>>(
                          future: ThingFS.thingsFuture(
                            thingReferences: requiredDependencies.map((e) => e.required).toList(),
                          ),
                          builder: (context, snapshotThings) {
                            if (snapshotThings.connectionState != ConnectionState.done && !snapshotThings.hasData) {
                              return const Text("Loading things in dependencies... ");
                            }
                            return ThingsSelectionEditor(
                              excludedFromSearch: [thingRejection.id!],
                              alreadySelectedThings: requiredDependencies.map((e) => e.required).toList(),
                              onSave: (finalSelectedThings) async {
                                // GroupFS.updateMembers(groupId: widget.thingRejection.groupId, newMembers: finalSelectedUsers);
                                List<DependencyFS> finalSelectedDependencies = finalSelectedThings.map((e) {
                                  return DependencyFS(
                                    dependent: ThingReference(thingId: thingRejection.id!, groupId: thingRejection.groupId),
                                    required: ThingReference(thingId: e.id!, groupId: e.groupId),
                                  );
                                }).toList();
                                DependencyFS.deleteMany(dependencies: requiredDependencies);
                                DependencyFS.overrideMany(dependencies: finalSelectedDependencies);
                                await context.router.pop(); // Pop the dialog
                                rejectThing(thingId: thingRejection.id!, groupId: thingRejection.groupId, reason: reason, context: context);
                              },
                            );
                          });
                    }),
              );
            });
        break;

      /// LACK OF TIME
      case Reason.lackOfTime:
        Duration userOriginalSessionRemainingTime = UserFS.getRemainingSessionTime(user: LoggedUserProvider.instance.user);
        showDialog(
            context: context,
            builder: (BuildContext context) {
              return AlertDialog(
                content: OldDurationSelector(
                  title: "How much time do you have?",
                  initialMinDuration: null,
                  initialMaxDuration:
                      userOriginalSessionRemainingTime.inMinutes <= 0 ? Duration(minutes: DurationEditor.maxDurations[DurationEditor.maxDurations.length - 1]) : userOriginalSessionRemainingTime,
                  onSave: (newMin, newMax) async {
                    int thingDuration = 0; // convulated to DurationPicker.maxDuration[thingDuration] and DurationPicker.minDuration[thingDuration]
                    for (int i = 0; i < DurationEditor.maxDurations.length; i++) {
                      if (newMax.inMinutes >= DurationEditor.maxDurations[i]) {
                        thingDuration = i;
                      } else {
                        break;
                      }
                    }
                    thingDuration = (thingDuration + 1).clamp(0, DurationEditor.maxDurations.length - 1);
                    UserFS.updateSessionDuration(newSessionDuration: newMax);
                    ThingFS.durationChange(
                      thingId: thingRejection.id!,
                      groupId: thingRejection.groupId,
                      durationMin: Duration(minutes: DurationEditor.minDurations[thingDuration]),
                      durationMax: Duration(minutes: DurationEditor.maxDurations[thingDuration]),
                    );
                    await context.router.pop(); // Pop the dialog
                    rejectThing(thingId: thingRejection.id!, groupId: thingRejection.groupId, reason: reason, context: context);
                  },
                ),
              );
            });
        break;

      /// SCHEDULE
      case Reason.schedule:
        // TODO: Handle this case. Do what is said in the explanation (used in RejectionReasonCard) for this case
        rejectThing(thingId: thingRejection.id!, groupId: thingRejection.groupId, reason: reason, context: context);
        break;

      /// PRIORITY
      case Reason.priority:
        showDialog(
            context: context,
            builder: (BuildContext context) {
              return AlertDialog(
                content: OldPrioritySelector(
                  initialValue: thingRejection.priority,
                  onSave: (value) async {
                    ThingFS.overrideData(thing: thingRejection.copyWith(priority: value));
                    await context.router.pop(); // Pop the dialog
                    rejectThing(thingId: thingRejection.id!, groupId: thingRejection.groupId, reason: reason, context: context);
                  },
                ),
              );
            });
        break;

      /// DELETE
      case Reason.delete:
        FlutterShortcuts.showSimpleAlertDialog(context, 'Do you want to delete the Thing "${thingRejection.name}"?', actions: {
          "Cancel": null,
          "Ok": () => ThingFS.deleteSoftSwitch(thing: thingRejection, forceDeleted: true),
        });
        rejectThing(thingId: thingRejection.id!, groupId: thingRejection.groupId, reason: reason, context: context);
        break;

      /// COMPLETED
      case Reason.completed:
        ThingFS.completed(thing: thingRejection, forceCompletedStateTo: true);
        rejectThing(thingId: thingRejection.id!, groupId: thingRejection.groupId, reason: reason, context: context);
        break;

      /// OTHER
      case Reason.other:
        // TODO: Handle this case. Do what is said in the explanation (used in RejectionReasonCard) for this case
        rejectThing(thingId: thingRejection.id!, groupId: thingRejection.groupId, reason: reason, context: context);
        break;

      /// Unknown
      default:
        Debug.logError("Unknown reason to reject a Thing: $reason");
        break;
    }
  }
}

void rejectThing({required String groupId, required String thingId, required Reason reason, required BuildContext context}) {
  Debug.log("Thing rejection started (after thing properties alteration)");

  if (reason != Reason.delete) {
    ThingFS.reject(groupId: groupId, thingId: thingId);
  }
  if (LoggedUserProvider.instance.user.activeThing == thingId) {
    UserFS.updateActiveThing(newThing: null, removeActiveThingIfEqualsGivenThing: false);
  }

  Debug.log("Thing rejection finished. Now popping page.");

  context.router.pop(); // Pop the page
}
