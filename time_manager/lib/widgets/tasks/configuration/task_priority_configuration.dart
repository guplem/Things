import 'package:amplify_flutter/amplify_flutter.dart';
import 'package:flutter/material.dart';
import 'package:time_manager/poy/utils/debug.dart';
import 'package:time_manager/utils.dart';
import 'package:time_manager/widgets/elevated_button_custom.dart';

import '../../../models/ModelProvider.dart';

class TaskPriorityConfiguration extends StatefulWidget {
  Task task;
  Function(Task newTask) functionToCallOnceCompleted;

  TaskPriorityConfiguration({Key? key, required this.task, required this.functionToCallOnceCompleted}) : super(key: key);

  @override
  State<TaskPriorityConfiguration> createState() => _TaskPriorityConfigurationState();
}

class _TaskPriorityConfigurationState extends State<TaskPriorityConfiguration> {
  late double priority;

  get labelOfCurrentPriority {
    if (priority < 1 / 3) {
      return "If possible";
    } else if (priority <= 1 - 1 / 3) {
      return "It must be done";
    } else {
      return "As soon as possible";
    }
  }

  @override
  void initState() {
    priority = widget.task.priority ?? 1;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Slider(
            value: priority,
            onChanged: (double value) {
              setState(() {
                priority = value;
              });
            },
            label: labelOfCurrentPriority,
            min: 0.0,
            max: 1.0,
            divisions: 2,
          ),
          ElevatedButtonCustom(onPressed: _saveTask, child: const Text('Save'))
        ],
      ),
    );
  }

  Future<void> _saveTask() async {
    try {
      // to write data to DataStore, we simply pass an instance of a model to
      // Amplify.DataStore.save()
      Task newTask = widget.task.copyWith(priority: priority);
      await Amplify.DataStore.save(newTask);
      try {
        widget.functionToCallOnceCompleted(newTask);
      } catch (e) {
        Debug.logError('An error occurred in the callback function: $e');
      }
    } catch (e) {
      Debug.logError('An error occurred while saving Task: $e');
    }
  }
}
