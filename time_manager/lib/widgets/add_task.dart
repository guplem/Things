import 'package:flutter/material.dart';
import 'package:time_manager/models/ModelProvider.dart';
import 'package:time_manager/widgets/create_new_task.dart';

class AddTask extends StatefulWidget {
  const AddTask({Key? key}) : super(key: key);

  @override
  State<AddTask> createState() => _AddTaskState();
}

class _AddTaskState extends State<AddTask> {
  Task? task;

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
          Text("Create a new task", style: Theme.of(context).textTheme.headline5),
          CreateNewTask(functionToCallOnceCompleted: taskCreated),
        ],
      ),
    );
  }

  taskCreated(Task newTask) {
    print("NEXT STEP HERE"); // TODO
  }
}
