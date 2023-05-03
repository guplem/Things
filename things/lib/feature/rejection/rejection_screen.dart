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
  bool authorized = true;

  @override
  void initState() {
    super.initState();

    GroupFS.groupsOfUserFuture().then((groups) {
      if (!groups.map((e) => e.id).contains(widget.groupId)) {
        // User does not have access
        setState(() => authorized = false);
      } else {
        // Load the thing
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
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!authorized) {
      return Center(child: Text(localizedText(context).unauthorized));
    }

    return ScaffoldCustom(
      pageTitle: localizedText(context).reject,
      appBar: AppBar(
        title: Text(localizedText(context).reject),
        // Column(children: const [TitleOfCard(title: "Reject a Thing"), DescriptionText("Pick a reason to reject this Thing")]),
      ),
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
                  onButtonPressed: thing == null ? null : () => rejectWithReason(Reason.location),
                  explanation: "Set a location for this Thing",
                  title: "Wrong location",
                  image: Image.asset("assets/images/location.png")),
              RejectionReasonCard(
                  onButtonPressed: thing == null ? null : () => rejectWithReason(Reason.collaborator),
                  explanation: "Add a member to this Thing's group",
                  title: "Somebody else is required",
                  image: Image.asset("assets/images/friends.png")),
              RejectionReasonCard(
                  onButtonPressed: thing == null ? null : () => rejectWithReason(Reason.dependency),
                  explanation: "Add a requirement for this Thing",
                  title: "Another Thing must be completed before",
                  image: Image.asset("assets/images/list.png")),
              const Gap.horizontal(),
            ]),
            const TitleSection("Time", padded: true),
            Column(children: [
              const Gap.horizontal(),
              RejectionReasonCard(
                  onButtonPressed: thing == null ? null : () => rejectWithReason(Reason.lackOfTime),
                  explanation: "Select the available time that you have right now and set a minimum free time requirement for this Thing above it",
                  title: "Not enough time",
                  image: Image.asset("assets/images/hourglass.png")),
              RejectionReasonCard(
                  onButtonPressed: thing == null ? null : () => rejectWithReason(Reason.schedule),
                  explanation: "Set a schedule for this Thing (start date, repetitions, etc.)",
                  title: "Can't be done right now",
                  image: Image.asset("assets/images/schedule.png")),
              const Gap.horizontal(),
            ]),
            const TitleSection("Thing Properties", padded: true),
            Column(children: [
              const Gap.horizontal(),
              RejectionReasonCard(
                  onButtonPressed: thing == null ? null : () => rejectWithReason(Reason.priority),
                  explanation: "Set the priority level for this Thing",
                  title: "Not a priority",
                  image: Image.asset("assets/images/bring.png")),
              RejectionReasonCard(
                  onButtonPressed: thing == null
                      ? null
                      : () => FlutterShortcuts.showSimpleAlertDialog(context, "Has this task been already completed or do you want to delete it?", actions: {
                            "Delete": () => rejectWithReason(Reason.delete),
                            "Mask as completed": () => rejectWithReason(Reason.completed),
                          }),
                  explanation: "Mark this things as completed or delete it",
                  title: "This Thing is no longer required",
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
                onPressed: thing == null ? null : () => rejectWithReason(Reason.other),
                child: const Text("Other"),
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

  Future<void> rejectWithReason(Reason reason) async {
    if (thing == null) {
      Debug.logError("Null thing can not be rejected. Probably the thing is still loading, but triggering this method should not be possible if so.");
      return;
    }
    ThingFS thingRejection = thing!;
    switch (reason) {
      case Reason.location:
        // TODO: Handle this case. Do what is said in the explanation (used in RejectionReasonCard) for this case
        reject(reason, thingId: thingRejection.id!, groupId: thingRejection.groupId);
        break;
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
                        onSave: (finalSelectedUsers) {
                          GroupFS.updateMembers(groupId: thingRejection.groupId, newMembers: finalSelectedUsers.map((e) => e.id!));
                          context.router.pop();
                          reject(reason, thingId: thingRejection.id!, groupId: thingRejection.groupId);
                        },
                      );
                    }),
              );
            });
        break;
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
                              onSave: (finalSelectedThings) {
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
                                context.router.pop();
                                reject(reason, thingId: thingRejection.id!, groupId: thingRejection.groupId);
                              },
                            );
                          });
                    }),
              );
            });
        break;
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
                  // onCancel: () => context.router.pop(),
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
                    reject(reason, thingId: thingRejection.id!, groupId: thingRejection.groupId);
                  },
                ),
              );
            });
        break;
      case Reason.schedule:
        // TODO: Handle this case. Do what is said in the explanation (used in RejectionReasonCard) for this case
        reject(reason, thingId: thingRejection.id!, groupId: thingRejection.groupId);
        break;
      case Reason.priority:
        showDialog(
            context: context,
            builder: (BuildContext context) {
              return AlertDialog(
                content: PrioritySelector(
                  initialValue: thingRejection.priority,
                  onSave: (value) async {
                    ThingFS.overrideData(thing: thingRejection.copyWith(priority: value), context: context);
                    reject(reason, thingId: thingRejection.id!, groupId: thingRejection.groupId);
                    if (mounted) context.router.pop();
                  },
                ),
              );
            });
        break;
      case Reason.delete:
        FlutterShortcuts.showSimpleAlertDialog(context, 'Do you want to delete the Thing "${thingRejection.name}"?', actions: {
          "Cancel": null,
          "Ok": () {
            ThingFS.deleteSoft(context, thing: thingRejection, forceDeleted: true);
            reject(reason, thingId: thingRejection.id!, groupId: thingRejection.groupId);
          }
        });
        break;
      case Reason.completed:
        ThingFS.completed(context, thing: thingRejection, forceCompletedStateTo: true);
        reject(reason, thingId: thingRejection.id!, groupId: thingRejection.groupId);
        break;
      case Reason.other:
        // TODO: Handle this case. Do what is said in the explanation (used in RejectionReasonCard) for this case
        reject(reason, thingId: thingRejection.id!, groupId: thingRejection.groupId);
        break;
      default:
        Debug.logError("Unknown reason to reject a Thing: $reason");
        reject(reason, thingId: thingRejection.id!, groupId: thingRejection.groupId);
        break;
    }
  }

  void reject(Reason reason, {required String groupId, required String thingId}) {
    // TODO: Save data about the rejection in the database to be able to do some statistics

    if (reason != Reason.delete) {
      // If not, the thing will be saved after deleting it. The "update" method didn't work out of the box with the "lastRejection" parameter (as DateTime)
      ThingFS.reject(groupId: groupId, thingId: thingId, context: context);
    }
    if (Provider.of<LoggedUserProvider>(context).user.activeThing == thingId) {
      UserFS.updateActiveThing(newThing: null, context: context, removeActiveThingIfEqualsGivenThing: false);
    }
    if (mounted) context.router.pop();
  }
}
