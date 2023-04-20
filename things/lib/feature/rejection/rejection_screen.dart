import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:things/custom_widgets/scaffold.dart';
import 'package:things/feature/dependency/model/dependency_fs.dart';
import 'package:things/feature/group/model/group_fs.dart';
import 'package:things/feature/thing/model/thing_fs.dart';
import 'package:things/feature/thing/things_selector.dart';
import 'package:things/feature/user/model/user_fs.dart';
import 'package:things/l10n/wrapper.dart';
import 'package:things/theme/theme.dart';
import 'package:things/feature/user/logged_user_provider.dart';
import 'package:things/feature/duration/duration_picker.dart';
import 'package:things/feature/rejection/rejection_reason_card.dart';
import 'package:things/feature/duration/duration_selector.dart';
import 'package:things/feature/priority/priority_selector.dart';
import 'package:things/feature/user/users_selector.dart';
import 'package:things/utils/debug.dart';
import 'package:things/utils/flutter_shortcuts.dart';
import 'package:things/widgets/gap.dart';
import 'package:things/widgets/loading_spinner_indicator.dart';
import 'package:things/widgets/title_section.dart';

enum Reason { location, collaborator, dependency, lackOfTime, schedule, priority, delete, completed, other }

@RoutePage()
class RejectionScreen extends StatefulWidget {
  final ThingFS thing;
  final String? thingId;
  final String groupId;

  const RejectionScreen({Key? key, @PathParam.inherit("id") required this.thingId, @PathParam.inherit("group") required this.groupId, required this.thing}) : super(key: key);

  @override
  State<RejectionScreen> createState() => _RejectionScreenState();
}

class _RejectionScreenState extends State<RejectionScreen> {
  @override
  Widget build(BuildContext context) {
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
                  onButtonPressed: () => rejectWithReason(Reason.location), explanation: "Set a location for this Thing", title: "Wrong location", image: Image.asset("assets/images/location.png")),
              RejectionReasonCard(
                  onButtonPressed: () => rejectWithReason(Reason.collaborator),
                  explanation: "Add a member to this Thing's group",
                  title: "Somebody else is required",
                  image: Image.asset("assets/images/friends.png")),
              RejectionReasonCard(
                  onButtonPressed: () => rejectWithReason(Reason.dependency),
                  explanation: "Add a requirement for this Thing",
                  title: "Another Thing must be completed before",
                  image: Image.asset("assets/images/list.png")),
              const Gap.horizontal(),
            ]),
            const TitleSection("Time", padded: true),
            Column(children: [
              const Gap.horizontal(),
              RejectionReasonCard(
                  onButtonPressed: () => rejectWithReason(Reason.lackOfTime),
                  explanation: "Select the available time that you have right now and set a minimum free time requirement for this Thing above it",
                  title: "Not enough time",
                  image: Image.asset("assets/images/hourglass.png")),
              RejectionReasonCard(
                  onButtonPressed: () => rejectWithReason(Reason.schedule),
                  explanation: "Set a schedule for this Thing (start date, repetitions, etc.)",
                  title: "Can't be done right now",
                  image: Image.asset("assets/images/schedule.png")),
              const Gap.horizontal(),
            ]),
            const TitleSection("Thing Properties", padded: true),
            Column(children: [
              const Gap.horizontal(),
              RejectionReasonCard(
                  onButtonPressed: () => rejectWithReason(Reason.priority),
                  explanation: "Set the priority level for this Thing",
                  title: "Not a priority",
                  image: Image.asset("assets/images/bring.png")),
              RejectionReasonCard(
                  onButtonPressed: () => FlutterShortcuts.showSimpleAlertDialog(context, "Has this task been already completed or do you want to delete it?", actions: {"Delete":() => rejectWithReason(Reason.delete), "Mask as completed": () => rejectWithReason(Reason.completed)}),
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
                onPressed: () => rejectWithReason(Reason.other),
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

  rejectWithReason(Reason reason) async {
    switch (reason) {
      case Reason.location:
        // TODO: Handle this case. Do what is said in the explanation (used in RejectionReasonCard) for this case
        confirmRejection(reason, newThing: widget.thing);
        break;
      case Reason.collaborator:
        showDialog(
            context: context,
            builder: (BuildContext context) {
              return AlertDialog(
                content: FutureBuilder<List<UserFS>>(
                    future: UserFS.membersOfGroupFuture(groupId: widget.thing.groupId),
                    builder: (context, snapshotUsers) {
                      if (snapshotUsers.data == null && snapshotUsers.connectionState != ConnectionState.done) {
                        return const Center(child: LoadingSpinnerIndicator(text: "Loading group members"));
                      }
                      return UsersSelector(
                        excludedFromSearch: [Provider.of<LoggedUserProvider>(context, listen: false).user.id ?? ""],
                        alreadySelectedUsers: snapshotUsers.data ?? [],
                        onSave: (finalSelectedUsers) {
                          GroupFS.updateMembers(groupId: widget.thing.groupId, newMembers: finalSelectedUsers);
                          context.router.pop();
                          confirmRejection(reason, newThing: widget.thing);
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
                    future: DependencyFS.dependenciesOfThingFuture(thingId: widget.thing.id),
                    builder: (context, snapshotDependencies) {
                      List<DependencyFS> allDependencies = snapshotDependencies.data ?? [];
                      if (snapshotDependencies.data == null && snapshotDependencies.connectionState != ConnectionState.done) {
                        return const Text("Loading dependencies by rejection system...");
                      }
                      List<DependencyFS> requiredDependencies = (allDependencies).where((element) => element.requiredId != widget.thing.id).toList();
                      Debug.logDev("requiredDependencies = ${requiredDependencies.toString()}");
                      return FutureBuilder<List<ThingFS>>(
                          future: ThingFS.thingsFuture(
                            thingsIDs: requiredDependencies.map((dep) => dep.requiredId).toList(),
                            groupId: widget.thing.groupId,
                          ),
                          builder: (context, snapshotThings) {
                            if (snapshotThings.connectionState != ConnectionState.done && !snapshotThings.hasData) {
                              return const Text("Loading things in dependencies... ");
                            }
                            return ThingsSelector(
                              excludedFromSearch: [widget.thing.id!],
                              alreadySelectedThings: snapshotThings.data ?? [],
                              onSave: (finalSelectedThings) {
                                // GroupFS.updateMembers(groupId: widget.thing.groupId, newMembers: finalSelectedUsers);
                                List<DependencyFS> finalSelectedDependencies = finalSelectedThings.map((e) {
                                  return DependencyFS(
                                    dependentId: widget.thing.id!,
                                    dependentGroupId: widget.thing.groupId,
                                    requiredId: e.id!,
                                    requiredGroupId: e.groupId,
                                  );
                                }).toList();
                                DependencyFS.deleteMany(dependencies: requiredDependencies, context: context);
                                DependencyFS.saveMany(dependencies: finalSelectedDependencies, context: context);
                                context.router.pop();
                                confirmRejection(reason, newThing: widget.thing);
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
                    UserFS.setLoggedUserDuration(newSessionDuration: newMax, context: context);
                    ThingFS newThing = (await ThingFS.save(
                        thing: widget.thing
                            .copyWith(durationMin: Duration(minutes: DurationPicker.minDurations[thingDuration]), durationMax: Duration(minutes: DurationPicker.maxDurations[thingDuration])),
                        context: context));
                    confirmRejection(reason, newThing: newThing);
                  },
                ),
              );
            });
        break;
      case Reason.schedule:
        // TODO: Handle this case. Do what is said in the explanation (used in RejectionReasonCard) for this case
        confirmRejection(reason, newThing: widget.thing);
        break;
      case Reason.priority:
        showDialog(
            context: context,
            builder: (BuildContext context) {
              return AlertDialog(
                content: PrioritySelector(
                  initialValue: widget.thing.priority,
                  onSave: (value) async {
                    ThingFS newThing = (await ThingFS.save(thing: widget.thing.copyWith(priority: value), context: context));
                    confirmRejection(reason, newThing: newThing);
                    if (mounted) context.router.pop();
                  },
                ),
              );
            });
        break;
      case Reason.delete:
        FlutterShortcuts.showSimpleAlertDialog(context, 'Do you want to delete the Thing "${widget.thing.name}"?', actions: {
          "Cancel": null,
          "Ok": () {
            ThingFS.delete(context, thing: widget.thing, forceDeletedTo: true);
            confirmRejection(reason, newThing: widget.thing);
          }
        });
        break;
      case Reason.completed:
        ThingFS.completed(context, thing: widget.thing, forceCompletedTo: true).then((completedThing) {
          return confirmRejection(reason, newThing: completedThing);
        });
        break;
      case Reason.other:
        // TODO: Handle this case. Do what is said in the explanation (used in RejectionReasonCard) for this case
        confirmRejection(reason, newThing: widget.thing);
        break;
      default:
        Debug.logError("Unknown reason to reject a Thing: $reason");
        confirmRejection(reason, newThing: widget.thing);
        break;
    }
  }

  confirmRejection(Reason reason, {required ThingFS newThing}) async {
    // TODO: Save data about the rejection in the database to be able to do some statistics
    // Amplify.DataStore.save(
    //   FeedbackMessage(
    //       category: FeedbackCategory.TASK_REJECTION_REASON,
    //       mainInformation: reason.toString(),
    //       secondaryInformation: "", //additionalText, // TODO: Other should display a text field that should allow for additional moments that should be saved in the DB
    //       logs: "{Task Name: ${newThing.name}} \n{Task Description: ${newThing.description}}"),
    // );

    if (reason != Reason.delete) {
      // If not, the thing will be saved after deleting it. The "update" method didn't work out of the box with the "lastRejection" parameter (as DateTime)
      ThingFS.rejectThingFuture(thing: newThing, context: context);
    }
    UserFS.removeActiveThingLoggedUser(context: context);
    if (mounted) context.router.pop();
  }
}
