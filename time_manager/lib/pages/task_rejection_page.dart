import 'package:amplify_flutter/amplify_flutter.dart';
import 'package:flutter/material.dart';
import 'package:time_manager/models/ModelProvider.dart';
import 'package:time_manager/widgets/section_title.dart';
import 'package:time_manager/poy/utils/flutter_shortcuts.dart';
import 'package:time_manager/utils.dart';
import 'package:time_manager/widgets/elevated_button_custom.dart';
import 'package:time_manager/widgets/tasks/configuration/task_priority_configuration.dart';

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
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text("What is the reason to reject this task?"),
          DropdownButton<String>(
            value: selectedRejectionReason,
            icon: const Icon(Icons.arrow_downward),
            elevation: 16,
            underline: Container(
              height: 2,
              color: Theme.of(context).colorScheme.primary,
            ),
            onChanged: (newValue) {
              setState(() {
                selectedRejectionReason = newValue!;
              });
            },
            items: <String>[
              'I am not in the proper location',
              'Now it is not the time',
              'I need more time',
              'Depends on another task',
              'Not a priority',
              'Another person is needed',
              'Not interested anymore',
              'The task is wrong, should be edited',
              ...databaseRejectionOptions,
              'Other',
            ].map<DropdownMenuItem<String>>((String value) {
              return DropdownMenuItem<String>(
                value: value,
                child: Text(value),
              );
            }).toList(),
          ),
          if (selectedRejectionReason == "Other")
            TextFormField(controller: _otherTextFieldController, decoration: const InputDecoration(filled: true, labelText: 'Reason')),
          const SizedBox(height: 50),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text("Cancel"),
              ),
              const SizedBox(width: 50),
              ElevatedButtonCustom(
                onPressed: () {
                  String additionalText = "";
                  if (selectedRejectionReason == "Other") {
                    // TODO: Proper text field
                    additionalText = _otherTextFieldController.text;
                  }
                  // Save feedback message
                  Amplify.DataStore.save(FeedbackMessage(
                      category: FeedbackCategory.TASK_REJECTION_REASON,
                      mainInformation: selectedRejectionReason,
                      secondaryInformation: additionalText,
                      logs: "{Task Name: ${widget.task.name}} \n{Task Description: ${widget.task.description}}"));

                  // Update User Data
                  Utils.getUserData().then((userData) {
                    Amplify.DataStore.save(userData.copyWith(selectedTaskId: ""));
                  });

                  // Update task rejection date
                  Task updatedTask = widget.task.copyWith(lastRejection: TemporalDateTime(DateTime.now()));
                  Amplify.DataStore.save(updatedTask);

                  if (selectedRejectionReason == "Not a priority") {
                    FlutterShortcuts.showInBottomSheet(
                        context: context,
                        child: Column(
                          children: [
                            SectionTitle("Set a priority"),
                            TaskPriorityConfiguration(
                                task: updatedTask,
                                functionToCallOnceCompleted: (task) {
                                  FlutterShortcuts.pop(context);
                                  FlutterShortcuts.pop(context);
                                }),
                          ],
                        ));
                  } else {
                    FlutterShortcuts.pop(context);
                  }
                },
                child: const Text("Reject task"),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
