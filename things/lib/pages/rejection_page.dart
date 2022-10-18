import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:things/models/group_fs.dart';
import 'package:things/models/thing_fs.dart';
import 'package:things/models/user_fs.dart';
import 'package:things/poy/theme/custom_theme.dart';
import 'package:things/poy/utils/debug.dart';
import 'package:things/poy/utils/flutter_shortcuts.dart';
import 'package:things/poy/widgets/full_screen_glass_morphism_dialog.dart';
import 'package:things/providers/logged_user_provider.dart';
import 'package:things/widgets/rejection_reason_card.dart';
import 'package:things/widgets/selectors/users_selector.dart';
import 'package:things/widgets/title_of_card.dart';
import 'package:things/widgets/title_section.dart';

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
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const TitleSection("Dependency", padded: true),
            SingleChildScrollView(
              clipBehavior: Clip.none,
              physics: const BouncingScrollPhysics(),
              scrollDirection: Axis.horizontal,
              child: Row(children: [
                const SizedBox(width: CustomTheme.spaceHorizontal * 0.7),
                RejectionReasonCard(
                    onButtonPressed: () => rejectWithReason(Reason.Location), buttonText: "Location", explanation: "A specific location is required", image: Image.asset("assets/images/location.png")),
                RejectionReasonCard(
                    onButtonPressed: () => rejectWithReason(Reason.Collaborator),
                    buttonText: "Collaborator",
                    explanation: "Somebody else is required",
                    image: Image.asset("assets/images/friends.png")),
                RejectionReasonCard(
                    onButtonPressed: () => rejectWithReason(Reason.Dependency), buttonText: "Thing", explanation: "Another Thing must be completed", image: Image.asset("assets/images/list.png")),
                const SizedBox(width: CustomTheme.spaceHorizontal * 0.7),
              ]),
            ),
            const TitleSection("Time", padded: true),
            SingleChildScrollView(
              clipBehavior: Clip.none,
              physics: const BouncingScrollPhysics(),
              scrollDirection: Axis.horizontal,
              child: Row(children: [
                const SizedBox(width: CustomTheme.spaceHorizontal * 0.7),
                RejectionReasonCard(
                    onButtonPressed: () => rejectWithReason(Reason.LackOfTime),
                    buttonText: "Not enough",
                    explanation: "There is not enough time right now",
                    image: Image.asset("assets/images/hourglass.png")),
                RejectionReasonCard(
                    onButtonPressed: () => rejectWithReason(Reason.Schedule), buttonText: "Not now", explanation: "Right now is not the proper time", image: Image.asset("assets/images/schedule.png")),
                const SizedBox(width: CustomTheme.spaceHorizontal * 0.7),
              ]),
            ),
            const TitleSection("Thing Properties", padded: true),
            SingleChildScrollView(
              clipBehavior: Clip.none,
              physics: const BouncingScrollPhysics(),
              scrollDirection: Axis.horizontal,
              child: Row(children: [
                const SizedBox(width: CustomTheme.spaceHorizontal * 0.7),
                RejectionReasonCard(
                    onButtonPressed: () => rejectWithReason(Reason.Priority),
                    buttonText: "Priority",
                    explanation: "The Thing is not as high a priority",
                    image: Image.asset("assets/images/bring.png")),
                RejectionReasonCard(
                    onButtonPressed: () => rejectWithReason(Reason.Delete), buttonText: "Delete", explanation: "This Thing is no longer required", image: Image.asset("assets/images/delete.png")),
                const SizedBox(width: CustomTheme.spaceHorizontal * 0.7),
              ]),
            ),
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
    );
  }

  rejectWithReason(Reason reason) async {
    switch (reason) {
      case Reason.Location:
        // TODO: Handle this case.
        confirmRejection(reason, newThing: widget.thing);
        break;
      case Reason.Collaborator:
        Navigator.of(context).push(FullScreenGlassMorphismDialog(
          child: UsersSelector(
            excludedFromSearch: [Provider.of<LoggedUserProvider>(context, listen: false).user.id ?? ""],
            alreadySelectedUsers: await UserFS.membersOfGroupFuture(groupId: widget.thing.groupId),
            onSave: (finalSelectedUsers) {
              GroupFS.updateMembers(groupId: widget.thing.groupId, newMembers: finalSelectedUsers);
              FlutterShortcuts.pop(context);
              confirmRejection(reason, newThing: widget.thing);
            },
          ),
        ));
        break;
      case Reason.Dependency:
        // TODO: Handle this case.
        confirmRejection(reason, newThing: widget.thing);
        break;
      case Reason.LackOfTime:
        // TODO: Handle this case.
        confirmRejection(reason, newThing: widget.thing);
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
        //         Amplify.DataStore.save(newTask);
        //         Amplify.DataStore.save(newUserData);
        //         confirmRejection(reason, newThing: widget.thing);
        //         FlutterShortcuts.pop(context);
        //         FlutterShortcuts.pop(context);
        //       },
        //     ),
        //   ),
        // );
        break;
      case Reason.Schedule:
        // TODO: Handle this case.
        confirmRejection(reason, newThing: widget.thing);
        break;
      case Reason.Priority:
        // TODO: Handle this case.
        confirmRejection(reason, newThing: widget.thing);
        // Navigator.of(context).push(
        //   FullScreenGlassMorphismDialog(
        //     child: TaskPriorityRejection(
        //       initialPriority: widget.thing.priority ?? taskDefaults.priority,
        //       onSave: (newPriority) async {
        //         Amplify.DataStore.save(userData.copyWith(selectedTaskId: ""));
        //         Amplify.DataStore.save(widget.thing.copyWith(lastRejection: TemporalDateTime(DateTime.now()), priority: newPriority));
        //         confirmRejection(reason, newThing: widget.thing);
        //         FlutterShortcuts.pop(context);
        //         FlutterShortcuts.pop(context);
        //       },
        //     ),
        //   ),
        // );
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
        // TODO: Handle this case.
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

    ThingFS.rejectThing(thing: newThing);
    UserFS.removeActiveThingLoggedUser(context: context);
    FlutterShortcuts.pop(context);
  }
}
