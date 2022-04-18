import 'package:amplify_flutter/amplify_flutter.dart';
import 'package:flutter/material.dart';
import 'package:time_manager/models/ModelProvider.dart';
import 'package:time_manager/poy/full_screen_glass_morphism_dialog.dart';
import 'package:time_manager/poy/utils/debug.dart';
import 'package:time_manager/poy/utils/flutter_shortcuts.dart';
import 'package:time_manager/utils.dart';
import 'package:time_manager/widgets/cards/card_custom.dart';
import 'package:time_manager/widgets/session/configuration/task_duration_rejection.dart';
import 'package:time_manager/widgets/session/configuration/task_missing_collaborators_rejection.dart';
import 'package:time_manager/widgets/session/configuration/task_priority_rejection.dart';
import 'package:time_manager/widgets/tasks/configuration/task_duration_configuration.dart';
import 'package:time_manager/widgets/tasks/task_rejection_reason_card.dart';
import 'package:time_manager/theme/custom_theme.dart';
import 'package:time_manager/widgets/texts/description_text.dart';
import 'package:time_manager/widgets/texts/section_title.dart';
import 'package:time_manager/widgets/texts/section_title_padded.dart';
import 'package:time_manager/widgets/user_input/duration_picker_custom.dart';

enum Reason { Location, Collaborator, TaskDependency, LackOfTime, Schedule, Priority, Delete, Other }

class TaskRejectionPage extends StatefulWidget {
  Task task;
  UserData userData;

  TaskRejectionPage({Key? key, required this.task, required this.userData}) : super(key: key);

  @override
  State<TaskRejectionPage> createState() => _TaskRejectionPageState();
}

class _TaskRejectionPageState extends State<TaskRejectionPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          children: const [SectionTitle("Reject a Task"), DescriptionText("Pick a reason to reject this task")],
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

  rejectWithReason(Reason reason) async {
    switch (reason) {
      case Reason.Location:
        Amplify.DataStore.save(widget.userData.copyWith(selectedTaskId: ""));
        // TODO: Handle this case:
        Amplify.DataStore.save(widget.task.copyWith(lastRejection: TemporalDateTime(DateTime.now())));
        saveFeedbackMessage(reason);
        FlutterShortcuts.pop(context);
        break;
      case Reason.Collaborator:
        Navigator.of(context).push(FullScreenGlassMorphismDialog(
          child: TaskMissingCollaboratorsRejection(
            task: widget.task,
            onSave: (missingUsers) async {
              Amplify.DataStore.save(widget.userData.copyWith(selectedTaskId: ""));

              Amplify.DataStore.query(TaskParticipation.classType, where: TaskParticipation.TASK.eq(widget.task.id)).then((taskParticipations) async {
                List<UserData> newUsers = missingUsers.where((missingUser) => ! (taskParticipations.map((e) => e.user)).contains(missingUser.user)).toList();
                for(UserData newUser in newUsers ) {
                  Amplify.DataStore.save(TaskParticipation(accepted: false, task: widget.task.id, user: newUser.user));
                  // TODO: Search if it is possible to save them with one call instead of doing one call per user
                }
              });

              // TODO: IMPORTANT --> Save the missingUsers in userData and avoid showing tasks linked to a user-participation of a missing user saved in the userData

              Amplify.DataStore.save(widget.task.copyWith(lastRejection: TemporalDateTime(DateTime.now())));
              saveFeedbackMessage(reason);
              FlutterShortcuts.pop(context);
              FlutterShortcuts.pop(context);
            },
          ),
        ));
        break;
      case Reason.TaskDependency:
        await Amplify.DataStore.save(widget.userData.copyWith(selectedTaskId: ""));
        // TODO: Handle this case:
        Amplify.DataStore.save(widget.task.copyWith(lastRejection: TemporalDateTime(DateTime.now())));
        saveFeedbackMessage(reason);
        FlutterShortcuts.pop(context);
        break;
      case Reason.LackOfTime:
        Navigator.of(context).push(
          FullScreenGlassMorphismDialog(
            child: DurationPickerCustom(
              title: "How much time do you have?",
              initialDuration: Utils.getRemainingSessionTime(widget.userData),
              onCancel: () => FlutterShortcuts.pop(context),
              onSave: (newDur) async {
                UserData newUserData = widget.userData.copyWith(
                  selectedTaskId: "",
                  sessionStart: TemporalDateTime(DateTime.now()),
                  maxSessionDuration: TemporalTime(DateTime.fromMillisecondsSinceEpoch(newDur.inMilliseconds)),
                );
                Task newTask = widget.task.copyWith(
                  lastRejection: TemporalDateTime(DateTime.now()),
                );
                if (newDur.inMinutes <= 5) {
                  newTask = newTask.copyWith(
                    durationMin: TemporalTime(DateTime.fromMillisecondsSinceEpoch(const Duration(minutes: 5).inMilliseconds)),
                    durationMax: TemporalTime(DateTime.fromMillisecondsSinceEpoch(const Duration(minutes: 30).inMilliseconds)),
                  );
                } else if (newDur.inMinutes <= 30) {
                  newTask = newTask.copyWith(
                    durationMin: TemporalTime(DateTime.fromMillisecondsSinceEpoch(const Duration(minutes: 30).inMilliseconds)),
                    durationMax: TemporalTime(DateTime.fromMillisecondsSinceEpoch(const Duration(minutes: 90).inMilliseconds)),
                  );
                } else /*if (newDur.inMinutes <= 90)*/ {
                  newTask = newTask.copyWith(
                    durationMin: TemporalTime(DateTime.fromMillisecondsSinceEpoch(const Duration(minutes: 90).inMilliseconds)),
                    durationMax: TemporalTime(DateTime.fromMillisecondsSinceEpoch(Duration(minutes: TaskDurationConfiguration.minutesInADay).inMilliseconds)),
                  );
                }
                Amplify.DataStore.save(newTask);
                Amplify.DataStore.save(newUserData);
                saveFeedbackMessage(reason);
                FlutterShortcuts.pop(context);
                FlutterShortcuts.pop(context);
              },
            ),
          ),
        );
        break;
      case Reason.Schedule:
        Amplify.DataStore.save(widget.userData.copyWith(selectedTaskId: ""));
        // TODO: Handle this case:
        Amplify.DataStore.save(widget.task.copyWith(lastRejection: TemporalDateTime(DateTime.now())));
        saveFeedbackMessage(reason);
        FlutterShortcuts.pop(context);
        break;
      case Reason.Priority:
        Navigator.of(context).push(
          FullScreenGlassMorphismDialog(
            child: TaskPriorityRejection(
              initialPriority: widget.task.priority ?? taskDefaults.priority,
              onSave: (newPriority) async {
                Amplify.DataStore.save(widget.userData.copyWith(selectedTaskId: ""));
                Amplify.DataStore.save(widget.task.copyWith(lastRejection: TemporalDateTime(DateTime.now()), priority: newPriority));
                saveFeedbackMessage(reason);
                FlutterShortcuts.pop(context);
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
            Amplify.DataStore.save(widget.userData.copyWith(selectedTaskId: ""));
            Amplify.DataStore.delete(widget.task);
            saveFeedbackMessage(reason);
            FlutterShortcuts.pop(context);
          }
        });
        break;
      case Reason.Other:
        await Amplify.DataStore.save(widget.userData.copyWith(selectedTaskId: ""));
        // TODO: Handle this case:
        Amplify.DataStore.save(widget.task.copyWith(lastRejection: TemporalDateTime(DateTime.now())));
        saveFeedbackMessage(reason);
        FlutterShortcuts.pop(context);
        break;
      default:
        Debug.logError("Unknown reason to reject a task: " + reason.toString());
        Amplify.DataStore.save(widget.userData.copyWith(selectedTaskId: ""));
        Amplify.DataStore.save(widget.task.copyWith(lastRejection: TemporalDateTime(DateTime.now())));
        saveFeedbackMessage(reason);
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
