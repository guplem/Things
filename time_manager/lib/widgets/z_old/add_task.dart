import 'package:flutter/material.dart';
import 'package:time_manager/models/ModelProvider.dart';
import 'package:time_manager/poy/utils/flutter_shortcuts.dart';
import 'package:time_manager/widgets/z_old/create_new_task.dart';
import 'package:time_manager/widgets/elevated_button_custom.dart';
import 'package:time_manager/widgets/tasks/configuration/task_priority_configuration.dart';

class AddTask extends StatefulWidget {
  const AddTask({Key? key}) : super(key: key);

  @override
  State<AddTask> createState() => _AddTaskState();
}

class _AddTaskState extends State<AddTask> {
  Task? task;
  int step = 0;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 2.0),
            height: 5,
            width: 30,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(5),
              color: Colors.black12,
            ),
          ),
          ...getStepWidgets(),
        ],
      ),
    );
  }

  getStepWidgets() {
    switch (step) {
      case 0:
        return [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text("Create a new task", style: Theme.of(context).textTheme.headline5),
          ),
          // CreateNewTask(functionToCallOnceCompleted: taskCreated),
        ];
      case 1:
        return [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text("Set its priority", style: Theme.of(context).textTheme.headline5),
          ),
          TaskPriorityConfiguration(functionToCallOnceCompleted: taskCreated, task: task!),
        ];
    }
    return [ElevatedButtonCustom(onPressed: () => FlutterShortcuts.pop(context), child: Text("Exit"))];
  }

  taskCreated(Task newTask) {
    setState(() {
      task = newTask;
      step++;
    });
  }
}
