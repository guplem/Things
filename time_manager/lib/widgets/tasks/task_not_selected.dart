import 'package:amplify_flutter/amplify_flutter.dart';
import 'package:flutter/material.dart';
import 'package:time_manager/models/ModelProvider.dart';
import 'package:time_manager/poy/utils/debug.dart';
import 'package:time_manager/theme/custom_theme.dart';
import 'package:time_manager/utils.dart';
import 'package:time_manager/widgets/elevated_button_custom.dart';

class TaskNotSelected extends StatefulWidget {
  const TaskNotSelected({Key? key}) : super(key: key);

  @override
  State<TaskNotSelected> createState() => _TaskNotSelectedState();
}

class _TaskNotSelectedState extends State<TaskNotSelected> {

  String message = "No active task";

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 150,
      child: Padding(
        padding: CustomTheme.standardHorizontalPadding,
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: CustomTheme.standardSeparation),
          ElevatedButtonCustom(
              child: const Text("Give me a task!"),
              onPressed: () async {
                UserData userData = await Utils.getUserData();

                Task? selectedTask = await Utils.getNewTaskToDo(userData);
                if (selectedTask != null) {
                  Amplify.DataStore.save(userData.copyWith(selectedTaskId: selectedTask.id));
                } else {
                  setState(() {
                    message = "None of your tasks can be done right now considering their configuration and the remaining time of the session";
                  });
                }
              }),
        ]),
      ),
    );
  }
}
