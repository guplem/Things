import 'package:amplify_flutter/amplify_flutter.dart';
import 'package:flutter/material.dart';
import 'package:time_manager/models/ModelProvider.dart';
import 'package:time_manager/theme/custom_theme.dart';
import 'package:time_manager/utils.dart';
import 'package:time_manager/widgets/elevated_button_custom.dart';

class TaskNotSelected extends StatelessWidget {
  const TaskNotSelected({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 150,
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        const Text("No active task"),
        const SizedBox(height: CustomTheme.standardSeparation),
        ElevatedButtonCustom(
            child: const Text("Give me a task!"),
            onPressed: () async {
              UserData userData = await Utils.getUserData();
              Task selectedTask = await Utils.getNewTaskToDo(userData);
              Amplify.DataStore.save(userData.copyWith(selectedTaskId: selectedTask.id));
            }),
      ]),
    );
  }
}
