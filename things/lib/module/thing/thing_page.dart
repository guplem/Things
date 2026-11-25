import "package:auto_route/auto_route.dart";
import "package:flutter/foundation.dart";
import "package:flutter/material.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/global/widgets/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/module/auth/logged_user_service.dart";
import "package:things/module/completion/completion_calendar_editor.dart";
import "package:things/module/dependency/data/dependency.dart";
import "package:things/module/dependency/dependencies_dependant_editor.dart";
import "package:things/module/dependency/dependencies_required_editor.dart";
import "package:things/module/dependency/dependency_helper.dart";
import "package:things/module/duration/duration_editor.dart";
import "package:things/module/frequency/frequency_data.dart";
import "package:things/module/frequency/frequency_editor.dart";
import "package:things/module/group/data/group_fs.dart";
import "package:things/module/group/data/group_repository.dart";
import "package:things/module/group/group_selector.dart";
import "package:things/module/importance/importance_editor.dart";
import "package:things/module/need/needs_editor.dart";
import "package:things/module/schedule/schedule_data.dart";
import "package:things/module/schedule/schedule_editor.dart";
import "package:things/module/thing/data/thing_fs.dart";
import "package:things/module/thing/data/thing_repository.dart";
import "package:things/module/user/data/user_repository.dart";
import "package:things/router/app_router.dart";
import "package:things/router/app_router.gr.dart";
import "package:things/theme/app_icons.dart";
import "package:things/theme/theme_custom.dart";

@RoutePage()
class ThingPage extends StatefulWidget {
  const ThingPage({@PathParam("thingId") required this.thingId, @PathParam("groupId") required this.groupId, super.key});

  final String groupId;
  final String thingId;

  @override
  State<ThingPage> createState() => _ThingPageState();
}

class _ThingPageState extends State<ThingPage> {
  //ALL THE VALUES OF THE THING THAT WILL BE EDITED AND LATER, SAVED:
  String? name;
  String? description;
  double? importance;
  Set<String>? needs;
  Duration? durationMin, durationMax;
  ScheduleData? schedule;
  FrequencyData? frequency;
  List<DateTime>? completionDates;
  Set<Dependency>? dependencies;
  Map<Dependency, ThingFS>? dependants;

  // PAGE CONFIGURATION VARIABLES
  final ValueNotifier<bool> savingNotifier = ValueNotifier<bool>(false);
  final ValueNotifier<String?> forbidingSaveErrorNotifier = ValueNotifier<String?>(null);

  /// Whether to show raw JSON data instead of the regular editor UI
  bool _rawMode = false;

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
                  leading: const AppBarBackButton(),
                  title: Text("${localizedText(context).thing(1)} ${localizedText(context).details}"),
                  actions: [
                    if (kDebugMode)
                      IconButton(
                        tooltip: _rawMode ? localizedText(context).details : "Raw Data",
                        icon: Icon(_rawMode ? AppIcons.edit : AppIcons.debug),
                        onPressed: () => setState(() => _rawMode = !_rawMode),
                      ),
                    if (savedThing != null)
                      IconButton(
                        tooltip: localizedText(context).delete,
                        icon: const Icon(AppIcons.delete),
                        onPressed: () {
                          showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: Text(localizedText(context).warning),
                              content: Text(
                                savedThing.deleted(date: DateTime.now())
                                    ? localizedText(context).deletePermanently
                                    : localizedText(context).deleteWarning(savedThing.nameFormatted),
                              ),
                              actions: [
                                TextButton(onPressed: () => AppRouter().maybePop(), child: Text(localizedText(context).cancel)),
                                FilledButton(
                                  onPressed: () {
                                    if (savedThing.deleted(date: DateTime.now())) {
                                      ThingRepository().deleteHard(parentDocumentIds: [savedThing.groupId], documentIds: {savedThing.id!});
                                      AppRouter().popUntilPoppedRouteWithName(ThingRoute.name);
                                    } else {
                                      ThingRepository().deleteSoftSwitch(thing: savedThing, forceDeleted: true);
                                      AppRouter().popUntilPoppedRouteWithName(ThingRoute.name);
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
                          children: [
                            const Icon(AppIcons.save),
                            Text("  ${localizedText(context).save} "),
                          ], // Spaces for proper positioning of icon-text inside the button
                        ),
                      ),
                    );
                  },
                ),
                bodyBuilder: (BuildContext context, ScrollController scrollController) {
                  // Raw mode: Show JSON data for debugging
                  if (_rawMode) {
                    return RawDataView(
                      title: "${localizedText(context).thing(1)} Raw Data",
                      data: {
                        "savedThing": savedThing?.toMap(),
                        "localEdits": {
                          "name": name,
                          "description": description,
                          "importance": importance,
                          "needs": needs?.toList(),
                          "durationMin": durationMin?.inSeconds,
                          "durationMax": durationMax?.inSeconds,
                          "schedule": schedule != null
                              ? {"start": schedule!.start?.toIso8601String(), "weeklySchedule": schedule!.weeklySchedule.toString()}
                              : null,
                          "frequency": frequency != null
                              ? {
                                  "repetitions": frequency!.repetitions,
                                  "repetitionsUnit": frequency!.repetitionsUnit.name,
                                  "wait": frequency!.wait,
                                  "waitUnit": frequency!.waitUnit.name,
                                  "finishDate": frequency!.finishDate?.toIso8601String(),
                                }
                              : null,
                          "completionDates": completionDates?.map((d) => d.toIso8601String()).toList(),
                          "dependencies": dependencies?.map((d) => d.toMap()).toList(),
                          "dependants": dependants?.map((k, v) => MapEntry(k.toMap().toString(), v.toMap())),
                        },
                        "hasModifications": _hasModifications(savedThing),
                        "forbidingSaveError": forbidingSaveErrorNotifier.value,
                      },
                    );
                  }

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
                                  icon: const Icon(AppIcons.restore),
                                  label: Text(localizedText(context).restore),
                                  onPressed: () {
                                    if (savedThing == null) return;
                                    ThingRepository().deleteSoftSwitch(thing: savedThing, forceDeleted: false);
                                  },
                                ),
                              ],
                            )
                          : Column(
                              children: [
                                const Gap.vertical(),
                                _buildGroupVisualization(context, savedThing),
                                const Gap.vertical(),
                                DataWidget.inCard(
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
                                  editor: ImportanceEditor(
                                    initialValue: savedThing?.importance,
                                    onUpdate: (newValue) {
                                      importance = newValue;
                                      setForbidingSaveErrorsFor(savedThing);
                                    },
                                  ),
                                ),
                                const Gap.vertical(),
                                DataWidget.inCard(
                                  title: localizedText(context).need(2),
                                  helpMessage: localizedText(context).needsLongDescription,
                                  editor: NeedsEditor(
                                    initialValue: savedThing?.needs,
                                    groupId: widget.groupId,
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
                                      if (savedThing != null) warnIfDependantWillBeEternallyBlocked(context, _getUpdated(savedThing));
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
                                      schedule = newValue;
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
                                        warnIfCircularDependencies(context, _getUpdated(savedThing));
                                        warnIfDependencyWillBeEternallyBlocked(context, _getUpdated(savedThing));
                                      }
                                      setForbidingSaveErrorsFor(savedThing);
                                    },
                                  ),
                                ),
                                const Gap.vertical(),
                                DataWidget.inCard(
                                  title: localizedText(context).dependantThings,
                                  editor: DependenciesDependantEditor(
                                    thingId: savedThing?.id,
                                    groupId: savedThing?.groupId,
                                    initialValue: savedThing?.dependantsOfThing(allThings: ThingRepository().rawData),
                                    onUpdate: (newValue) {
                                      dependants = newValue;
                                      if (savedThing != null) {
                                        warnIfCircularDependencies(context, _getUpdated(savedThing));
                                        warnIfDependantWillBeEternallyBlocked(context, _getUpdated(savedThing));
                                      }
                                      setForbidingSaveErrorsFor(savedThing);
                                    },
                                  ),
                                ),
                                const Gap.vertical(),
                                DataWidget.inCard(
                                  title: localizedText(context).completionDates,
                                  editor: CompletionCalendarEditor(
                                    initialValue: savedThing?.completionDates,
                                    onUpdate: (newValue) {
                                      completionDates = newValue;
                                      setForbidingSaveErrorsFor(savedThing);
                                    },
                                  ),
                                ),
                                const Gap.vertical(),
                                ValueListenableBuilder(
                                  valueListenable: forbidingSaveErrorNotifier,
                                  builder: (context, forbidingSaveError, _) {
                                    return Column(
                                      crossAxisAlignment: CrossAxisAlignment.center,
                                      children: [
                                        if (forbidingSaveError != null)
                                          Text(
                                            forbidingSaveError,
                                            style: ThemeCustom.textTheme(context).bodySmall?.copyWith(color: ThemeCustom.colorScheme(context).error),
                                          ),
                                        if (forbidingSaveError != null) const Gap.vertical(),
                                        FilledButton(
                                          onPressed: saving || forbidingSaveError != null
                                              ? null
                                              : () => _save(savedThing).then((_) => AppRouter().maybePopOnNextFrame()),
                                          child: Text(localizedText(context).saveTheFem(localizedText(context).thing(1))),
                                        ),
                                      ],
                                    );
                                  },
                                ),
                                const Gap.vertical(),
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
  // -------------- WIDGETS ------------ //
  // ----------------------------------- //

  /// Builds a visualization of the group the Thing belongs to with an option to change it
  Widget _buildGroupVisualization(BuildContext context, ThingFS? savedThing) {
    return AreaCard(
      child: Padding(
        padding: ThemeCustom.paddingInnerCard,
        child: Row(
          children: [
            Icon(AppIcons.group, color: ThemeCustom.colorScheme(context).primary),
            const Gap.horizontal(),
            Expanded(
              child: ValueListenableBuilder<GroupFS?>(
                valueListenable: GroupRepository().get([savedThing?.groupId ?? widget.groupId]).first,
                builder: (BuildContext context, GroupFS? group, Widget? child) {
                  return Text(
                    group?.nameFormatted ?? localizedText(context).loading(localizedText(context).group(1)),
                    style: ThemeCustom.textTheme(context).titleMedium,
                    overflow: TextOverflow.ellipsis,
                  );
                },
              ),
            ),
            if (savedThing?.id != null)
              ValueListenableBuilder(
                valueListenable: forbidingSaveErrorNotifier,
                builder: (context, forbiddingSaveError, child) {
                  return IconButton(
                    tooltip: localizedText(context).switchGroup,
                    icon: const Icon(AppIcons.switchChange),
                    onPressed: forbiddingSaveError == null
                        ? null
                        : () {
                            // Open popup to select a new group
                            DataWidget.inPopup(
                              context,
                              title: localizedText(context).selectTheMasc(localizedText(context).group(1)),
                              editor: (BuildContext dialogContext) => GroupSelector(
                                initialValue: savedThing!.groupId,
                                excludeFromResults: {savedThing.groupId},
                                onUpdate: (GroupFS newGroup) async {
                                  AppRouter().maybePop();
                                  if (newGroup.id == null) return;

                                  final ThingFS? thingInNewGroup = await ThingRepository().moveToGroup(
                                    thing: savedThing,
                                    newGroupId: newGroup.id!,
                                    currentActiveThingId: LoggedUserService().userNotifier.value?.activeThing,
                                    updateActiveThingCallback: (ThingFS newThing) async {
                                      await UserRepository().updateActiveThing(newThing: newThing, removeActiveThingIfEqualsGivenThing: false);
                                    },
                                  );

                                  if (thingInNewGroup == null) {
                                    Debug.logError("Failed to move Thing to new group");
                                    return;
                                  }

                                  // Replace Route to the new thing in the new group
                                  AppRouter().maybePop();
                                },
                              ),
                            );
                          },
                  );
                },
              ),
          ],
        ),
      ),
    );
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
      finishDate: frequency != null ? frequency!.finishDate : savedThing.finishDate,
      startDate: schedule != null ? schedule!.start : savedThing.startDate,
      weeklySchedule: schedule != null ? schedule!.weeklySchedule : savedThing.weeklySchedule,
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

    Debug.logWarningIf(
      setForbidingSaveErrorsFor(savedThing) != null,
      "Trying to save a thing not allowed to be saved because of: ${forbidingSaveErrorNotifier.value}",
    );

    savingNotifier.value = true;

    ThingFS newThing = _getUpdated(savedThing).copyWith(updateDate: DateTime.now());
    await ThingRepository().set(objects: {newThing}, parentDocumentIds: [newThing.groupId]);

    // No need to set the savingNotifier to false, since the page will be popped. Setting it to false makes the "SaveBeforeExitWarning" to be shown
    // savingNotifier.value = false;
  }
}
