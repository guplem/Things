import 'package:amplify_flutter/amplify_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:time_manager/models/ModelProvider.dart';
import 'package:time_manager/widgets/tasks/task_rejection_reason_card.dart';
import 'package:time_manager/theme/custom_theme.dart';
import 'package:time_manager/widgets/card_custom.dart';
import 'package:time_manager/widgets/elevated_button_custom.dart';
import 'package:time_manager/widgets/section_title.dart';
import 'package:time_manager/widgets/section_title_padded.dart';

class TaskRejectionPage extends StatefulWidget {
  Task task;

  TaskRejectionPage({Key? key, required this.task}) : super(key: key);

  @override
  State<TaskRejectionPage> createState() => _TaskRejectionPageState();
}

class _TaskRejectionPageState extends State<TaskRejectionPage> {
  final _otherTextFieldController = TextEditingController();
  String selectedRejectionReason = "Other";
  Set<String> databaseRejectionOptions = {};

  @override
  void initState() {
    Amplify.DataStore.query(FeedbackMessage.classType, where: FeedbackMessage.MAININFORMATION.eq("Other")).then((feedbacks) {
      setState(() {
        databaseRejectionOptions =
            feedbacks.where((element) => (element.secondaryInformation != null && element.secondaryInformation != "")).map((e) => e.secondaryInformation!).toSet();
      });
    });

    super.initState();
  }

  @override
  void dispose() {
    _otherTextFieldController.dispose();
    super.dispose();
  }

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
              physics: const BouncingScrollPhysics(),
              scrollDirection: Axis.horizontal,
              child: Row(children: [
                SizedBox(width: CustomTheme.standardHorizontalPadding.left * 0.7),
                TaskRejectionReasonCard(buttonText: "Location", explanation: "A specific location is required", image: Image.asset("assets/images/location.png")),
                TaskRejectionReasonCard(buttonText: "Collaborator", explanation: "Somebody else is required", image: Image.asset("assets/images/friends.png")),
                TaskRejectionReasonCard(buttonText: "Task", explanation: "Another task must be completed", image: Image.asset("assets/images/list.png")),
                SizedBox(width: CustomTheme.standardHorizontalPadding.right * 0.7),
              ]),
            ),
            const SectionTitlePadded("Time"),
            SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              scrollDirection: Axis.horizontal,
              child: Row(children: [
                SizedBox(width: CustomTheme.standardHorizontalPadding.left * 0.7),
                TaskRejectionReasonCard(buttonText: "Not enough", explanation: "There is not enough time right now", image: Image.asset("assets/images/hourglass.png")),
                TaskRejectionReasonCard(buttonText: "Not now", explanation: "Right now is not the proper time", image: Image.asset("assets/images/schedule.png")),
                SizedBox(width: CustomTheme.standardHorizontalPadding.right * 0.7),
              ]),
            ),
            const SectionTitlePadded("Task Properties"),
            SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              scrollDirection: Axis.horizontal,
              child: Row(children: [
                SizedBox(width: CustomTheme.standardHorizontalPadding.left * 0.7),
                TaskRejectionReasonCard(buttonText: "Priority", explanation: "The task is not as high a priority", image: Image.asset("assets/images/bring.png")),
                TaskRejectionReasonCard(buttonText: "Delete", explanation: "This task is no longer required", image: Image.asset("assets/images/delete.png")),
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
                onPressed: () {},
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
    // return Scaffold(
    //   body: Column(
    //     mainAxisAlignment: MainAxisAlignment.center,
    //     children: [
    //       const Text("What is the reason to reject this task?"),
    //       DropdownButton<String>(
    //         value: selectedRejectionReason,
    //         icon: const Icon(Icons.arrow_downward),
    //         elevation: 16,
    //         underline: Container(
    //           height: 2,
    //           color: Theme.of(context).colorScheme.primary,
    //         ),
    //         onChanged: (newValue) {
    //           setState(() {
    //             selectedRejectionReason = newValue!;
    //           });
    //         },
    //         items: <String>[
    //           'I am not in the proper location',
    //           'Now it is not the time',
    //           'I need more time',
    //           'Depends on another task',
    //           'Not a priority',
    //           'Another person is needed',
    //           'Not interested anymore',
    //           'The task is wrong, should be edited',
    //           ...databaseRejectionOptions,
    //           'Other',
    //         ].map<DropdownMenuItem<String>>((String value) {
    //           return DropdownMenuItem<String>(
    //             value: value,
    //             child: Text(value),
    //           );
    //         }).toList(),
    //       ),
    //       if (selectedRejectionReason == "Other")
    //         TextFormField(controller: _otherTextFieldController, decoration: const InputDecoration(filled: true, labelText: 'Reason')),
    //       const SizedBox(height: CustomTheme.standardSeparation * 3),
    //       Row(
    //         mainAxisAlignment: MainAxisAlignment.center,
    //         children: [
    //           TextButton(
    //             onPressed: () => Navigator.of(context).pop(),
    //             child: const Text("Cancel"),
    //           ),
    //           const SizedBox(width: 50),
    //           ElevatedButtonCustom(
    //             child: const Text("Reject task"),
    //             onPressed: () {
    //               String additionalText = "";
    //               if (selectedRejectionReason == "Other") {
    //                 additionalText = _otherTextFieldController.text;
    //               }
    //               // Save feedback message
    //               Amplify.DataStore.save(FeedbackMessage(
    //                   category: FeedbackCategory.TASK_REJECTION_REASON,
    //                   mainInformation: selectedRejectionReason,
    //                   secondaryInformation: additionalText,
    //                   logs: "{Task Name: ${widget.task.name}} \n{Task Description: ${widget.task.description}}"));
    //
    //               // Update User Data
    //               Utils.getUserData().then((userData) {
    //                 Amplify.DataStore.save(userData.copyWith(selectedTaskId: ""));
    //               });
    //
    //               // Update task rejection date
    //               Task updatedTask = widget.task.copyWith(lastRejection: TemporalDateTime(DateTime.now()));
    //               Amplify.DataStore.save(updatedTask);
    //
    //               if (selectedRejectionReason == "Not a priority") {
    //                 Navigator.of(context).push(
    //                   FullScreenGlassMorphismDialog(
    //                     child: task_priority_rejection(
    //                       initialPriority: widget.task.priority ?? 1,
    //                       onSave: (newPriority) {
    //                         Amplify.DataStore.save(widget.task.copyWith(priority: newPriority));
    //                         FlutterShortcuts.pop(context);
    //                       },
    //                     ),
    //                   ),
    //                 );
    //               } else {
    //                 FlutterShortcuts.pop(context);
    //               }
    //             },
    //           ),
    //         ],
    //       ),
    //     ],
    //   ),
    // );
  }
}
