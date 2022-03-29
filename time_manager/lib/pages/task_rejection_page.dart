import 'package:amplify_flutter/amplify_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:time_manager/models/ModelProvider.dart';
import 'package:time_manager/poy/full_screen_glass_morphism_dialog.dart';
import 'package:time_manager/poy/utils/debug.dart';
import 'package:time_manager/poy/utils/flutter_shortcuts.dart';
import 'package:time_manager/utils.dart';
import 'package:time_manager/widgets/tasks/rejection/task_duration_rejection.dart';
import 'package:time_manager/widgets/tasks/rejection/task_priority_rejection.dart';
import 'package:time_manager/widgets/tasks/task_rejection_reason_card.dart';
import 'package:time_manager/theme/custom_theme.dart';
import 'package:time_manager/widgets/section_title.dart';
import 'package:time_manager/widgets/section_title_padded.dart';

enum Reason { Location, Collaborator, TaskDependency, LackOfTime, Schedule, Priority, Delete, Other }

class TaskRejectionPage extends StatefulWidget {
  Task task;

  TaskRejectionPage({Key? key, required this.task}) : super(key: key);

  @override
  State<TaskRejectionPage> createState() => _TaskRejectionPageState();
}

class _TaskRejectionPageState extends State<TaskRejectionPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          children: [
            const SectionTitle("Reject a Task"),
            Text(
              "Pick a reason to reject this task",
              style: Theme.of(context).textTheme.subtitle1,
            )
          ],
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SectionTitlePadded("Dependency"),
            SingleChildScrollView(
              clipBehavior: Clip.none,
              physics: const BouncingScrollPhysics(),
              scrollDirection: Axis.horizontal,
              child: Row(children: [
                SizedBox(width: CustomTheme.standardHorizontalPadding.left * 0.7),
                TaskRejectionReasonCard(
                    onButtonPressed: () => rejectWithReason(Reason.Location),
                    buttonText: "Location",
                    explanation: "A specific location is required",
                    image: Image.asset("assets/images/location.png")),
                TaskRejectionReasonCard(
                    onButtonPressed: () => rejectWithReason(Reason.Collaborator),
                    buttonText: "Collaborator",
                    explanation: "Somebody else is required",
                    image: Image.asset("assets/images/friends.png")),
                TaskRejectionReasonCard(
                    onButtonPressed: () => rejectWithReason(Reason.TaskDependency),
                    buttonText: "Task",
                    explanation: "Another task must be completed",
                    image: Image.asset("assets/images/list.png")),
                SizedBox(width: CustomTheme.standardHorizontalPadding.right * 0.7),
              ]),
            ),
            const SectionTitlePadded("Time"),
            SingleChildScrollView(
              clipBehavior: Clip.none,
              physics: const BouncingScrollPhysics(),
              scrollDirection: Axis.horizontal,
              child: Row(children: [
                SizedBox(width: CustomTheme.standardHorizontalPadding.left * 0.7),
                TaskRejectionReasonCard(
                    onButtonPressed: () => rejectWithReason(Reason.LackOfTime),
                    buttonText: "Not enough",
                    explanation: "There is not enough time right now",
                    image: Image.asset("assets/images/hourglass.png")),
                TaskRejectionReasonCard(
                    onButtonPressed: () => rejectWithReason(Reason.Schedule),
                    buttonText: "Not now",
                    explanation: "Right now is not the proper time",
                    image: Image.asset("assets/images/schedule.png")),
                SizedBox(width: CustomTheme.standardHorizontalPadding.right * 0.7),
              ]),
            ),
            const SectionTitlePadded("Task Properties"),
            SingleChildScrollView(
              clipBehavior: Clip.none,
              physics: const BouncingScrollPhysics(),
              scrollDirection: Axis.horizontal,
              child: Row(children: [
                SizedBox(width: CustomTheme.standardHorizontalPadding.left * 0.7),
                TaskRejectionReasonCard(
                    onButtonPressed: () => rejectWithReason(Reason.Priority),
                    buttonText: "Priority",
                    explanation: "The task is not as high a priority",
                    image: Image.asset("assets/images/bring.png")),
                TaskRejectionReasonCard(
                    onButtonPressed: () => rejectWithReason(Reason.Delete),
                    buttonText: "Delete",
                    explanation: "This task is no longer required",
                    image: Image.asset("assets/images/delete.png")),
                SizedBox(width: CustomTheme.standardHorizontalPadding.right * 0.7),
              ]),
            ),
            const SizedBox(
              height: CustomTheme.standardSeparation,
            ),
            Align(
              alignment: Alignment.center,
              //padding: CustomTheme.standardHorizontalPadding,
              child: TextButton(
                onPressed: () => rejectWithReason(Reason.Other),
                child: const Text("Other"),
              ),
            ),
            const SizedBox(
              height: CustomTheme.standardSeparation * 2,
            ),
          ],
        ),
      ),
    );
  }

  rejectWithReason(Reason reason) {
    switch (reason) {
      case Reason.Location:
        Utils.getUserData().then((userData) async {
          await Amplify.DataStore.save(userData.copyWith(selectedTaskId: ""));
          // TODO: Handle this case:
          await Amplify.DataStore.save(widget.task.copyWith(lastRejection: TemporalDateTime(DateTime.now())));
          await saveFeedbackMessage(reason);
        });
        FlutterShortcuts.pop(context);
        break;
      case Reason.Collaborator:
        Utils.getUserData().then((userData) async {
          await Amplify.DataStore.save(userData.copyWith(selectedTaskId: ""));
          // TODO: Handle this case:
          await Amplify.DataStore.save(widget.task.copyWith(lastRejection: TemporalDateTime(DateTime.now())));
          await saveFeedbackMessage(reason);
        });
        FlutterShortcuts.pop(context);
        break;
      case Reason.TaskDependency:
        Utils.getUserData().then((userData) async {
          await Amplify.DataStore.save(userData.copyWith(selectedTaskId: ""));
          // TODO: Handle this case:
          await Amplify.DataStore.save(widget.task.copyWith(lastRejection: TemporalDateTime(DateTime.now())));
          await saveFeedbackMessage(reason);
        });
        FlutterShortcuts.pop(context);
        break;
      case Reason.LackOfTime:
        Navigator.of(context).push(
          FullScreenGlassMorphismDialog(
            child: TaskDurationRejection(
              initialMinDuration: widget.task.durationMin?.getDateTime(),
              initialMaxDuration: widget.task.durationMax?.getDateTime(),
              onSave: (newMin, newMax) async {
                Utils.getUserData().then((userData) async {
                  var userDataModified = userData;

                  if (newMin != null && newMin.millisecondsSinceEpoch >= 250000 /* < 5 minutes*/) {
                    // TODO: change all "250000" in the project for a minimum standard time threshold
                    int remainingSessionTimeMilliseconds = Utils.getRemainingSessionTime(userData).inMilliseconds;
                    if (newMin.millisecondsSinceEpoch < remainingSessionTimeMilliseconds || remainingSessionTimeMilliseconds < 0) {
                      print("UPDATING USER SESSION TO ${TemporalTime(newMin)}");
                      userDataModified = userData.copyWith(sessionStart: TemporalDateTime(DateTime.now()), maxSessionDuration: TemporalTime(newMin));
                      print("USER SESSION UPDATED");
                    }
                  }

                  await Amplify.DataStore.save(userDataModified.copyWith(selectedTaskId: ""));
                  print("SAVING REJECTION: min ${newMin == null ? null : TemporalTime(newMin)}, max ${newMax == null ? null : TemporalTime(newMax)}");
                  await Amplify.DataStore.save(widget.task.copyWith(
                      lastRejection: TemporalDateTime(DateTime.now()),
                      durationMin: newMin == null ? null : TemporalTime(newMin),
                      durationMax: newMax == null ? null : TemporalTime(newMax)));
                  print("SENT REJECTION");
                  await saveFeedbackMessage(reason);
                });

                // print("SAVING REJECTION: min ${newMin == null ? null : TemporalTime(newMin)}, max ${newMax == null ? null : TemporalTime(newMax)}");
                // await Amplify.DataStore.save(widget.task.copyWith(
                //     lastRejection: TemporalDateTime(DateTime.now()),
                //     durationMin: newMin == null ? null : TemporalTime(newMin),
                //     durationMax: newMax == null ? null : TemporalTime(newMax)));
                // print("SENT REJECTION");
                // if (newMin != null && newMin.millisecondsSinceEpoch >= 250000 /* < 5 minutes*/) {
                //   Utils.getUserData().then((userData) async {
                //     int remainingSessionTimeMilliseconds = Utils.getRemainingSessionTime(userData).inMilliseconds;
                //     if (newMin.millisecondsSinceEpoch < remainingSessionTimeMilliseconds || remainingSessionTimeMilliseconds < 0) {
                //       print("UPDATING USER SESSION TO ${TemporalTime(newMin)}");
                //       await Amplify.DataStore.save(userData.copyWith(sessionStart: TemporalDateTime(DateTime.now()), maxSessionDuration: TemporalTime(newMin)));
                //       print("SENT UPDATE");
                //     }
                //     await saveFeedbackMessage(reason);
                //   });
                // }

                FlutterShortcuts.pop(context);
              },
            ),
          ),
        );
        break;
      case Reason.Schedule:
        Utils.getUserData().then((userData) async {
          await Amplify.DataStore.save(userData.copyWith(selectedTaskId: ""));
          // TODO: Handle this case:
          await Amplify.DataStore.save(widget.task.copyWith(lastRejection: TemporalDateTime(DateTime.now())));
          await saveFeedbackMessage(reason);
        });
        FlutterShortcuts.pop(context);
        break;
      case Reason.Priority:
        Navigator.of(context).push(
          FullScreenGlassMorphismDialog(
            child: TaskPriorityRejection(
              initialPriority: widget.task.priority ?? 1,
              onSave: (newPriority) {
                Utils.getUserData().then((userData) async {
                  await Amplify.DataStore.save(userData.copyWith(selectedTaskId: ""));
                  await Amplify.DataStore.save(widget.task.copyWith(lastRejection: TemporalDateTime(DateTime.now()), priority: newPriority));
                  await saveFeedbackMessage(reason);
                });
                FlutterShortcuts.pop(context);
              },
            ),
          ),
        );
        break;
      case Reason.Delete:
        FlutterShortcuts.showAlertDialog(context, 'Do you want to delete the task "${widget.task.name}"?', actions: {
          "Cancel": null,
          "Ok": () async {
            Utils.getUserData().then((userData) async {
              await Amplify.DataStore.save(userData.copyWith(selectedTaskId: ""));
              await Amplify.DataStore.delete(widget.task);
              await saveFeedbackMessage(reason);
            });
            FlutterShortcuts.pop(context);
          }
        });
        break;
      case Reason.Other:
        Utils.getUserData().then((userData) async {
          await Amplify.DataStore.save(userData.copyWith(selectedTaskId: ""));
          // TODO: Handle this case:
          await Amplify.DataStore.save(widget.task.copyWith(lastRejection: TemporalDateTime(DateTime.now())));
          await saveFeedbackMessage(reason);
        });
        FlutterShortcuts.pop(context);
        break;
      default:
        Debug.logError("Unknown reason to reject a task: " + reason.toString());
        Utils.getUserData().then((userData) async {
          await Amplify.DataStore.save(userData.copyWith(selectedTaskId: ""));
          await Amplify.DataStore.save(widget.task.copyWith(lastRejection: TemporalDateTime(DateTime.now())));
          await saveFeedbackMessage(reason);
        });
        FlutterShortcuts.pop(context);
        break;
    }
  }

  saveFeedbackMessage(Reason reason) async {
    await Amplify.DataStore.save(
      FeedbackMessage(
          category: FeedbackCategory.TASK_REJECTION_REASON,
          mainInformation: reason.toString(),
          secondaryInformation: "", //additionalText, // TODO: Other should display a text field that should allow for additional moments that should be saved in the DB
          logs: "{Task Name: ${widget.task.name}} \n{Task Description: ${widget.task.description}}"),
    );
  }
}
