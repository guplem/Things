import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:things/models/dependency_fs.dart';
import 'package:things/models/group_fs.dart';
import 'package:things/models/thing_fs.dart';
import 'package:things/models/user_fs.dart';
import 'package:things/poy/extensions/string_extensions.dart';
import 'package:things/poy/theme/custom_theme.dart';
import 'package:things/poy/utils/debug.dart';
import 'package:things/poy/utils/flutter_shortcuts.dart';
import 'package:things/poy/widgets/center_column_dynamic_padding.dart';
import 'package:things/poy/widgets/full_screen_glass_morphism_dialog.dart';
import 'package:things/providers/logged_user_provider.dart';
import 'package:things/widgets/fields/dependencies_field.dart';
import 'package:things/widgets/rejection_reason_card.dart';
import 'package:things/widgets/selectors/priority_selector.dart';
import 'package:things/widgets/selectors/users_selector.dart';
import 'package:things/widgets/title_section.dart';

import '../widgets/selectors/things_selector.dart';

enum Reason { Location, Collaborator, Dependency, LackOfTime, Schedule, Priority, Delete, Other }

class RejectionPage extends StatefulWidget {
  ThingFS thing;

  RejectionPage({Key? key, required this.thing}) : super(key: key);

  @override
  State<RejectionPage> createState() => _RejectionPageState();
}

class _RejectionPageState extends State<RejectionPage> {
  @override
  Widget build(BuildContext context) {
    UserFS userData = Provider.of<LoggedUserProvider>(context, listen: false).user;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Reject Thing"),
        // Column(children: const [TitleOfCard(title: "Reject a Thing"), DescriptionText("Pick a reason to reject this Thing")]),
      ),
      body: CenterColumnDynamicPadding(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const TitleSection("Dependency", padded: true),
              Column(children: [
                const SizedBox(width: CustomTheme.spaceHorizontal * 0.7),
                RejectionReasonCard(
                    onButtonPressed: () => rejectWithReason(Reason.Location), explanation: "Set a location for this Thing", title: "Wrong location", image: Image.asset("assets/images/location.png")),
                RejectionReasonCard(
                    onButtonPressed: () => rejectWithReason(Reason.Collaborator),
                    explanation: "Add a member to this Thing's group",
                    title: "Somebody else is required",
                    image: Image.asset("assets/images/friends.png")),
                RejectionReasonCard(
                    onButtonPressed: () => rejectWithReason(Reason.Dependency),
                    explanation: "Add a requirement for this Thing",
                    title: "Another Thing must be completed before",
                    image: Image.asset("assets/images/list.png")),
                const SizedBox(width: CustomTheme.spaceHorizontal * 0.7),
              ]),
              const TitleSection("Time", padded: true),
              Column(children: [
                const SizedBox(width: CustomTheme.spaceHorizontal * 0.7),
                RejectionReasonCard(
                    onButtonPressed: () => rejectWithReason(Reason.LackOfTime),
                    explanation: "Set a minimum free time requirement for this Thing and set the time for the current session below it",
                    title: "There is not enough time right now",
                    image: Image.asset("assets/images/hourglass.png")),
                RejectionReasonCard(
                    onButtonPressed: () => rejectWithReason(Reason.Schedule),
                    explanation: "Set a schedule for this Thing",
                    title: "Right now is not the proper time",
                    image: Image.asset("assets/images/schedule.png")),
                const SizedBox(width: CustomTheme.spaceHorizontal * 0.7),
              ]),
              const TitleSection("Thing Properties", padded: true),
              Column(children: [
                const SizedBox(width: CustomTheme.spaceHorizontal * 0.7),
                RejectionReasonCard(
                    onButtonPressed: () => rejectWithReason(Reason.Priority),
                    explanation: "Set the priority level for this Thing",
                    title: "The Thing is not as high a priority",
                    image: Image.asset("assets/images/bring.png")),
                RejectionReasonCard(
                    onButtonPressed: () => rejectWithReason(Reason.Delete),
                    explanation: "Delete this Thing",
                    title: "This Thing is no longer required",
                    image: Image.asset("assets/images/delete.png")),
                const SizedBox(width: CustomTheme.spaceHorizontal * 0.7),
              ]),
              const SizedBox(
                height: CustomTheme.spaceVertical,
              ),
              Align(
                alignment: Alignment.center,
                //padding: CustomTheme.spaceHorizontal,
                child: TextButton(
                  onPressed: () => rejectWithReason(Reason.Other),
                  child: const Text("Other"),
                ),
              ),
              const SizedBox(
                height: CustomTheme.spaceVertical * 2,
              ),
            ],
          ),
        ),
      ),
    );
  }

  rejectWithReason(Reason reason) async {
    switch (reason) {
      case Reason.Location:
        // TODO: Handle this case. Do what is said in the explanation (used in RejectionReasonCard) for this case
        confirmRejection(reason, newThing: widget.thing);
        break;
      case Reason.Collaborator:
        Navigator.of(context).push(FullScreenGlassMorphismDialog(
          child: CenterColumnDynamicPadding(
            elevation: 1,
            child: UsersSelector(
              excludedFromSearch: [Provider.of<LoggedUserProvider>(context, listen: false).user.id ?? ""],
              alreadySelectedUsers: await UserFS.membersOfGroupFuture(groupId: widget.thing.groupId),
              onSave: (finalSelectedUsers) {
                GroupFS.updateMembers(groupId: widget.thing.groupId, newMembers: finalSelectedUsers);
                FlutterShortcuts.pop(context);
                confirmRejection(reason, newThing: widget.thing);
              },
            ),
          ),
        ));
        break;
      case Reason.Dependency:
        Navigator.of(context).push(FullScreenGlassMorphismDialog(
          child: CenterColumnDynamicPadding(
            elevation: 1,
            child: FutureBuilder<List<DependencyFS>>(
              future: DependencyFS.dependenciesOfThingFuture(thingId: widget.thing.id),
              builder: (context, snapshotDependencies) {
                List<DependencyFS> allDependencies = snapshotDependencies.data ?? [] ;
                if (snapshotDependencies.data == null && snapshotDependencies.connectionState != ConnectionState.done) {
                  return const Text("Loading dependencies by rejection system...");
                }
                List<DependencyFS> requiredDependencies = (allDependencies).where((element) => element.requiredId != widget.thing.id).toList();
                print("requiredDependencies = ${requiredDependencies.toString()}");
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
                        DependencyFS.deleteMany(dependencies: requiredDependencies);
                        DependencyFS.saveMany(dependencies: finalSelectedDependencies);
                        FlutterShortcuts.pop(context);
                        confirmRejection(reason, newThing: widget.thing);
                      },
                    );
                  }
                );
              }
            ),
          ),
        ));
        break;
      case Reason.LackOfTime:
        // TODO: Handle this case. Do what is said in the explanation (used in RejectionReasonCard) for this case. THE COMMENTED CODE SHOULD WORK with minimum modifications
        // todo: Move most of the (originally commented) code to the ThingFS and/or UserFS classes
        // Navigator.of(context).push(
        //   FullScreenGlassMorphismDialog(
        //     child: DurationPickerCustom(
        //       title: "How much time do you have?",
        //       initialDuration: Utils.getRemainingSessionTime(userData),
        //       onCancel: () => FlutterShortcuts.pop(context),
        //       onSave: (newDur) async {
        //         UserData newUserData = userData.copyWith(
        //           selectedTaskId: "",
        //           sessionStart: TemporalDateTime(DateTime.now()),
        //           maxSessionDuration: TemporalTime(DateTime.fromMillisecondsSinceEpoch(newDur.inMilliseconds)),
        //         );
        //         Task newTask = widget.thing.copyWith(
        //           lastRejection: TemporalDateTime(DateTime.now()),
        //         );
        //         if (newDur.inMinutes <= 5) {
        //           newTask = newTask.copyWith(
        //             durationMin: TemporalTime(DateTime.fromMillisecondsSinceEpoch(const Duration(minutes: 5).inMilliseconds)),
        //             durationMax: TemporalTime(DateTime.fromMillisecondsSinceEpoch(const Duration(minutes: 30).inMilliseconds)),
        //           );
        //         } else if (newDur.inMinutes <= 30) {
        //           newTask = newTask.copyWith(
        //             durationMin: TemporalTime(DateTime.fromMillisecondsSinceEpoch(const Duration(minutes: 30).inMilliseconds)),
        //             durationMax: TemporalTime(DateTime.fromMillisecondsSinceEpoch(const Duration(minutes: 90).inMilliseconds)),
        //           );
        //         } else /*if (newDur.inMinutes <= 90)*/ {
        //           newTask = newTask.copyWith(
        //             durationMin: TemporalTime(DateTime.fromMillisecondsSinceEpoch(const Duration(minutes: 90).inMilliseconds)),
        //             durationMax: TemporalTime(DateTime.fromMillisecondsSinceEpoch(Duration(minutes: TaskDurationConfiguration.minutesInADay).inMilliseconds)),
        //           );
        //         }
        confirmRejection(reason, newThing: widget.thing);
        //       },
        //     ),
        //   ),
        // );
        break;
      case Reason.Schedule:
        // TODO: Handle this case. Do what is said in the explanation (used in RejectionReasonCard) for this case
        confirmRejection(reason, newThing: widget.thing);
        break;
      case Reason.Priority:
        Navigator.of(context).push(FullScreenGlassMorphismDialog(
          child: CenterColumnDynamicPadding(
            elevation: 1,
            child: PrioritySelector(
              initialValue: widget.thing.priority,
              onSave: (value) async {
                ThingFS newThing = await ThingFS.save(thing: widget.thing.copyWith(priority: value));
                confirmRejection(reason, newThing: newThing);
                if (mounted) FlutterShortcuts.pop(context);
              },
            ),
          ),
        ));
        break;
      case Reason.Delete:
        FlutterShortcuts.showAlertDialog(context, 'Do you want to delete the Thing "${widget.thing.name}"?', actions: {
          "Cancel": null,
          "Ok": () async {
            ThingFS.delete(thing: widget.thing);
            confirmRejection(reason, newThing: widget.thing);
          }
        });
        break;
      case Reason.Other:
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

    if (reason != Reason.Delete) {
      // If not, the thing will be saved after deleting it. The "update" method didn't work out of the box with the "lastRejection" parameter (as DateTime)
      ThingFS.rejectThingFuture(thing: newThing);
    }
    UserFS.removeActiveThingLoggedUser(context: context);
    if (mounted) FlutterShortcuts.pop(context);
  }
}
