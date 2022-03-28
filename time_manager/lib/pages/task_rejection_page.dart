import 'package:amplify_flutter/amplify_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:time_manager/models/ModelProvider.dart';
import 'package:time_manager/poy/full_screen_glass_morphism_dialog.dart';
import 'package:time_manager/poy/utils/debug.dart';
import 'package:time_manager/poy/utils/flutter_shortcuts.dart';
import 'package:time_manager/utils.dart';
import 'package:time_manager/widgets/tasks/rejection/task_priority_rejection.dart';
import 'package:time_manager/widgets/tasks/task_rejection_reason_card.dart';
import 'package:time_manager/theme/custom_theme.dart';
import 'package:time_manager/widgets/card_custom.dart';
import 'package:time_manager/widgets/elevated_button_custom.dart';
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
      // TODO: Handle this case.
        registerRejectionInDatabase(reason);
        FlutterShortcuts.pop(context);
        break;
      case Reason.Collaborator:
      // TODO: Handle this case.
        registerRejectionInDatabase(reason);
        FlutterShortcuts.pop(context);
        break;
      case Reason.TaskDependency:
      // TODO: Handle this case.
        registerRejectionInDatabase(reason);
        FlutterShortcuts.pop(context);
        break;
      case Reason.LackOfTime:
      // TODO: Handle this case.
        registerRejectionInDatabase(reason);
        FlutterShortcuts.pop(context);
        break;
      case Reason.Schedule:
      // TODO: Handle this case.
        registerRejectionInDatabase(reason);
        FlutterShortcuts.pop(context);
        break;
      case Reason.Priority:
        Navigator.of(context).push(
          FullScreenGlassMorphismDialog(
            child: TaskPriorityRejection(
              initialPriority: widget.task.priority ?? 1,
              onSave: (newPriority) {
                Amplify.DataStore.save(widget.task.copyWith(priority: newPriority));
                FlutterShortcuts.pop(context);
                registerRejectionInDatabase(reason);
              },
            ),
          ),
        );
        break;
      case Reason.Delete:
        FlutterShortcuts.showAlertDialog(context, 'Do you want to delete the task "${widget.task.name}"?', actions: {"Cancel": null, "Ok": () async {
          registerRejectionInDatabase(reason);
          await Amplify.DataStore.delete(widget.task);
          FlutterShortcuts.pop(context);
        }});
        break;
      case Reason.Other:
      // TODO: Handle this case.
        registerRejectionInDatabase(reason);
        FlutterShortcuts.pop(context);
        break;
      default:
        Debug.logError("Unknown reason to reject a task: " + reason.toString());
        registerRejectionInDatabase(reason);
        FlutterShortcuts.pop(context);
        break;
    }
  }

  void registerRejectionInDatabase(Reason reason) {
    // Update User Data
    Utils.getUserData().then((userData) {
      Amplify.DataStore.save(userData.copyWith(selectedTaskId: ""));
    });

    // Update task rejection date
    Amplify.DataStore.save(widget.task.copyWith(lastRejection: TemporalDateTime(DateTime.now())));

    // Save feedback message
    Amplify.DataStore.save(
      FeedbackMessage(
          category: FeedbackCategory.TASK_REJECTION_REASON,
          mainInformation: reason.toString(),
          secondaryInformation: "", //additionalText, // TODO: Other should display a text field that should allow for additional moments that should be saved in the DB
          logs: "{Task Name: ${widget.task.name}} \n{Task Description: ${widget.task.description}}"),
    );
  }

}
