import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "package:provider/provider.dart";
import "package:things/custom_widgets/library.dart";
import "package:things/feature/dependency/model/dependency_fs.dart";
import "package:things/feature/group/model/group_fs.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/feature/thing/things_selector.dart";
import "package:things/feature/user/model/user_fs.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/theme/theme.dart";
import "package:things/feature/user/logged_user_provider.dart";
import "package:things/feature/duration/duration_picker.dart";
import "package:things/feature/rejection/rejection_reason_card.dart";
import "package:things/feature/duration/duration_selector.dart";
import "package:things/feature/priority/priority_selector.dart";
import "package:things/feature/user/users_selector.dart";
import "package:things/flutter_essentials/library.dart";

enum Reason { location, collaborator, dependency, lackOfTime, schedule, priority, delete, completed, other }

@RoutePage()
class RejectionScreen extends StatefulWidget {
  final ThingFS? thing;
  final String? thingId;
  final String groupId;

  const RejectionScreen({@PathParam("id") required this.thingId, @PathParam("groupId") required this.groupId, this.thing, Key? key}) : super(key: key);

  @override
  State<RejectionScreen> createState() => _RejectionScreenState();
}

class _RejectionScreenState extends State<RejectionScreen> {
  ThingFS? thing;

  @override
  void initState() {
    super.initState();

    GroupFS.groupsOfUserFuture().then((groups) {
      FlutterShortcuts.ensureResourceLoaded<ThingFS?>(
        resourceOriginal: widget.thing,
        loadFunction: () => ThingFS.thingFuture(thingId: widget.thingId!, groupId: widget.groupId),
        onceLoaded: (thingLoaded) {
          setState(() {
            thing = thingLoaded!;
            Debug.logSuccessDownload("Thing loaded: ${thing?.id}");
          });
        },
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return ScaffoldCustom(
      pageTitle: localizedText(context).reject,
      appBar: AppBar(title: Text(localizedText(context).reject)),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Gap.vertical(),
            TitleSection(localizedText(context).dependency(1), padded: true),
            Column(children: [
              const Gap.horizontal(),
              RejectionReasonCard(
                  onButtonPressed: thing == null ? null : () => updateThing(Reason.location, thing!),
                  explanation: "Set a location for this Thing", // Localize
                  title: "Wrong location", // Localize
                  image: Image.asset("assets/images/location.png")),
              RejectionReasonCard(
                  onButtonPressed: thing == null ? null : () => updateThing(Reason.collaborator, thing!),
                  explanation: "Add a member to this Thing's group", // Localize
                  title: "Somebody else is required", // Localize
                  image: Image.asset("assets/images/friends.png")),
              RejectionReasonCard(
                  onButtonPressed: thing == null ? null : () => updateThing(Reason.dependency, thing!),
                  explanation: "Add a requirement for this Thing", // Localize
                  title: "Another Thing must be completed before", // Localize
                  image: Image.asset("assets/images/list.png")),
              const Gap.horizontal(),
            ]),
            const TitleSection("Time", padded: true), // Localize
            Column(children: [
              const Gap.horizontal(),
              RejectionReasonCard(
                  onButtonPressed: thing == null ? null : () => updateThing(Reason.lackOfTime, thing!),
                  explanation: "Select the available time that you have right now and set a minimum free time requirement for this Thing above it", // Localize
                  title: "Not enough time", // Localize
                  image: Image.asset("assets/images/hourglass.png")),
              RejectionReasonCard(
                  onButtonPressed: thing == null ? null : () => updateThing(Reason.schedule, thing!),
                  explanation: "Set a schedule for this Thing (start date, repetitions, etc.)", // Localize
                  title: "Can't be done right now", // Localize
                  image: Image.asset("assets/images/schedule.png")),
              const Gap.horizontal(),
            ]),
            const TitleSection("Thing Properties", padded: true), // Localize
            Column(children: [
              const Gap.horizontal(),
              RejectionReasonCard(
                  onButtonPressed: thing == null ? null : () => updateThing(Reason.priority, thing!),
                  explanation: "Set the priority level for this Thing", // Localize
                  title: "Not a priority", // Localize
                  image: Image.asset("assets/images/bring.png")),
              RejectionReasonCard(
                  onButtonPressed: thing == null
                      ? null
                      : () => FlutterShortcuts.showSimpleAlertDialog(context, "Has this task been already completed or do you want to delete it?", actions: {
                            // Localize
                            "Delete": () => updateThing(Reason.delete, thing!), // Localize
                            "Mask as completed": () => updateThing(Reason.completed, thing!), // Localize
                          }),
                  explanation: "Mark this things as completed or delete it", // Localize
                  title: "This Thing is no longer required", // Localize
                  image: Image.asset("assets/images/delete.png")),
              const Gap.horizontal(),
            ]),
            const SizedBox(
              height: ThemeCustom.spaceVertical,
            ),
            Align(
              alignment: Alignment.center,
              //padding: CustomTheme.spaceHorizontal,
              child: TextButton(
                onPressed: thing == null ? null : () => updateThing(Reason.other, thing!),
                child: const Text("Other"), // Localize
              ),
            ),
            const SizedBox(
              height: ThemeCustom.spaceVertical,
            ),
          ],
        ),
      ),
    );
  }

// ----------------------------------- //
// -------------- LOGIC -------------- //
// ----------------------------------- //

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
                      return UsersSelector(
                        excludedFromSearch: [Provider.of<LoggedUserProvider>(context, listen: false).user.id ?? ""],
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
                      List<DependencyFS> requiredDependencies = (allDependencies).where((element) => element.requiredId != thingRejection.id).toList();
                      Debug.logDev("requiredDependencies = ${requiredDependencies.toString()}");
                      return FutureBuilder<List<ThingFS>>(
                          future: ThingFS.thingsFuture(
                            thingsIDs: requiredDependencies.map((dep) => dep.requiredId).toList(),
                            groupId: thingRejection.groupId,
                          ),
                          builder: (context, snapshotThings) {
                            if (snapshotThings.connectionState != ConnectionState.done && !snapshotThings.hasData) {
                              return const Text("Loading things in dependencies... ");
                            }
                            return ThingsSelector(
                              excludedFromSearch: [thingRejection.id!],
                              alreadySelectedThings: snapshotThings.data ?? [],
                              onSave: (finalSelectedThings) async {
                                // GroupFS.updateMembers(groupId: widget.thingRejection.groupId, newMembers: finalSelectedUsers);
                                List<DependencyFS> finalSelectedDependencies = finalSelectedThings.map((e) {
                                  return DependencyFS(
                                    dependentId: thingRejection.id!,
                                    dependentGroupId: thingRejection.groupId,
                                    requiredId: e.id!,
                                    requiredGroupId: e.groupId,
                                  );
                                }).toList();
                                DependencyFS.deleteMany(dependencies: requiredDependencies, context: context);
                                DependencyFS.overrideMany(dependencies: finalSelectedDependencies, context: context);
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
        Duration userOriginalSessionRemainingTime = UserFS.getRemainingSessionTime(user: Provider.of<LoggedUserProvider>(context, listen: false).user);
        showDialog(
            context: context,
            builder: (BuildContext context) {
              return AlertDialog(
                content: DurationSelector(
                  title: "How much time do you have?",
                  initialMinDuration: null,
                  initialMaxDuration:
                      userOriginalSessionRemainingTime.inMinutes <= 0 ? Duration(minutes: DurationPicker.maxDurations[DurationPicker.maxDurations.length - 1]) : userOriginalSessionRemainingTime,
                  onSave: (newMin, newMax) async {
                    int thingDuration = 0; // convulated to DurationPicker.maxDuration[thingDuration] and DurationPicker.minDuration[thingDuration]
                    for (int i = 0; i < DurationPicker.maxDurations.length; i++) {
                      if (newMax.inMinutes >= DurationPicker.maxDurations[i]) {
                        thingDuration = i;
                      } else {
                        break;
                      }
                    }
                    thingDuration = (thingDuration + 1).clamp(0, DurationPicker.maxDurations.length - 1);
                    UserFS.updateSessionDuration(newSessionDuration: newMax, context: context);
                    ThingFS.durationChange(
                      thingId: thingRejection.id!,
                      groupId: thingRejection.groupId,
                      durationMin: Duration(minutes: DurationPicker.minDurations[thingDuration]),
                      durationMax: Duration(minutes: DurationPicker.maxDurations[thingDuration]),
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
                content: PrioritySelector(
                  initialValue: thingRejection.priority,
                  onSave: (value) async {
                    ThingFS.overrideData(thing: thingRejection.copyWith(priority: value), context: context);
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
          "Ok": () => ThingFS.deleteSoft(context, thing: thingRejection, forceDeleted: true),
        });
        rejectThing(thingId: thingRejection.id!, groupId: thingRejection.groupId, reason: reason, context: context);
        break;

      /// COMPLETED
      case Reason.completed:
        ThingFS.completed(context, thing: thingRejection, forceCompletedStateTo: true);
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
    ThingFS.reject(groupId: groupId, thingId: thingId, context: context);
  }
  if (Provider.of<LoggedUserProvider>(context, listen: false).user.activeThing == thingId) {
    UserFS.updateActiveThing(newThing: null, context: context, removeActiveThingIfEqualsGivenThing: false);
  }

  Debug.log("Thing rejection finished. Now popping page.");

  context.router.pop(); // Pop the page
}
