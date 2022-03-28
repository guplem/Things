import 'package:flutter/material.dart';
import 'package:time_manager/widgets/card_custom.dart';
import 'package:time_manager/widgets/section_title.dart';

import '../../../models/ModelProvider.dart';

class TaskDurationConfiguration extends StatefulWidget {
  Duration initialValue;
  Function(double newValue) onUpdate;

  TaskDurationConfiguration({Key? key, required this.initialValue, required this.onUpdate}) : super(key: key);

  @override
  State<TaskDurationConfiguration> createState() => _TaskDurationConfigurationState();
}

class _TaskDurationConfigurationState extends State<TaskDurationConfiguration> {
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
    //priority = widget.initialValue;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return CardCustom(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle("Duration"),
          // Slider(
          //   value: priority,
          //   onChanged: (double value) {
          //     setState(() {
          //       priority = value;
          //       widget.onUpdate(value);
          //     });
          //   },
          //   label: labelOfCurrentPriority,
          //   min: 0.0,
          //   max: 1.0,
          //   divisions: 2,
          // ),
        ],
      ),
    );
  }

// Future<void> _saveTask() async {
//   try {
//     // to write data to DataStore, we simply pass an instance of a model to
//     // Amplify.DataStore.save()
//     Task newTask = widget.task.copyWith(priority: priority);
//     await Amplify.DataStore.save(newTask);
//     try {
//       widget.functionToCallOnceCompleted(newTask);
//     } catch (e) {
//       Debug.logError('An error occurred in the callback function: $e');
//     }
//   } catch (e) {
//     Debug.logError('An error occurred while saving Task: $e');
//   }
// }
}
