import 'package:amplify_flutter/amplify_flutter.dart';
import 'package:flutter/material.dart';
import 'package:time_manager/models/ModelProvider.dart';
import 'package:time_manager/theme/custom_theme.dart';
import 'package:time_manager/widgets/big_title.dart';
import 'package:time_manager/widgets/section_title.dart';
import 'package:time_manager/widgets/tasks/configuration/task_duration_configuration.dart';
import 'package:time_manager/widgets/tasks/configuration/task_priority_configuration.dart';
import 'package:time_manager/widgets/text_form_field_custom.dart';
import 'package:time_manager/poy/utils/debug.dart';
import 'package:time_manager/poy/utils/flutter_shortcuts.dart';
import 'package:time_manager/utils.dart';

class TaskDetailsPage extends StatefulWidget {
  Task? task;

  TaskDetailsPage({Key? key, required this.task}) : super(key: key);

  @override
  State<TaskDetailsPage> createState() => _TaskDetailsPageState();
}

class _TaskDetailsPageState extends State<TaskDetailsPage> {
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  late double priority;
  late Duration duration;

  @override
  void initState() {
    _nameController.text = widget.task?.name ?? "";
    _nameController.addListener(() {
      setState(() {});
    });
    _descriptionController.text = widget.task?.description ?? "";
    priority = widget.task?.priority ?? 1;
    duration = Duration(milliseconds: widget.task?.duration?.getDateTime().millisecondsSinceEpoch ?? 0);
    super.initState();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const SectionTitle("Task Details"),
      ),
      floatingActionButton: Visibility(
        visible: _nameController.text.isNotEmpty,
        child: FloatingActionButton.extended(
          onPressed: () => _saveTask(),
          tooltip: 'Save the task',
          label: Row(
            children: const [Icon(Icons.save), Text('  Save ')], // Spaces for proper positioning of icon-text inside the button
          ),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: CustomTheme.standardSeparation * 2),
          Padding(
            padding: CustomTheme.standardHorizontalPadding,
            child: BigTitle(widget.task?.name ?? "Create a new task"),
          ),
          const SizedBox(height: CustomTheme.standardSeparation * 2),
          TextFormFieldCustom(controller: _nameController, label: 'Name'),
          const SizedBox(height: CustomTheme.standardSeparation / 2),
          TextFormFieldCustom(controller: _descriptionController, label: 'Description'),
          const SizedBox(height: CustomTheme.standardSeparation / 2),
          TaskPriorityConfiguration(initialValue: priority, onUpdate: (newValue) => priority = newValue,),
          const SizedBox(height: CustomTheme.standardSeparation / 2),
          TaskDurationConfiguration(initialValue: duration, onUpdate: (newValue) => priority = newValue,)
        ],
      ),
    );
  }

  Future<void> _saveTask() async {
    // get the current text field contents
    String name = _nameController.text;
    String description = _descriptionController.text;

    // create a new Task from the form values
    // `isComplete` is also required, but should start false in a new Task
    late Task newTask;
    if (widget.task == null) {
      newTask = Task(
        creator: Utils.userId,
        completed: false,
        name: name,
      );
    } else {
      newTask = widget.task!.copyWith(
        name: name,
      );
    }

    newTask = newTask.copyWith(
      description: description.isNotEmpty ? description : null,
      priority: priority,
    );

    try {
      // to write data to DataStore, we simply pass an instance of a model to
      await Amplify.DataStore.save(newTask);
      FlutterShortcuts.pop(context);
    } catch (e) {
      Debug.logError('An error occurred while saving Task: $e');
    }
  }
}
