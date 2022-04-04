import 'package:amplify_flutter/amplify_flutter.dart';
import 'package:flutter/material.dart';
import 'package:time_manager/models/ModelProvider.dart';
import 'package:time_manager/theme/custom_theme.dart';
import 'package:time_manager/widgets/big_title.dart';
import 'package:time_manager/widgets/section_title.dart';
import 'package:time_manager/widgets/tasks/configuration/task_collaborators_configuration.dart';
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
  late final isTaskCreation;

  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  late double priority;
  late Duration? durationMin, durationMax;
  Set<UserData> collaborators = {};

  @override
  void initState() {
    isTaskCreation = widget.task == null;

    _nameController.text = widget.task?.name ?? "";
    _nameController.addListener(() => setState(() {}));
    _descriptionController.text = widget.task?.description ?? "";
    priority = widget.task?.priority ?? 1;
    durationMin = widget.task?.durationMin != null ? Duration(milliseconds: widget.task!.durationMin!.getDateTime().millisecondsSinceEpoch) : null;
    durationMax = widget.task?.durationMax != null ? Duration(milliseconds: widget.task!.durationMax!.getDateTime().millisecondsSinceEpoch) : null;

    if (isTaskCreation) {
      _setInitialCollaborators();
    } else {
      collaborators = widget.task?.collaborators?.toSet() ?? {};
    }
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
        title: SectionTitle((widget.task?.name != null) ? "Task Details" : "Create a new Task"),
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
      body: ListView(
        children: [
          // const SizedBox(height: CustomTheme.standardSeparation * 2),
          // Padding(
          //   padding: CustomTheme.standardHorizontalPadding,
          //   child: BigTitle(widget.task?.name ?? "Create a new task"),
          // ),
          TextFormFieldCustom(controller: _nameController, label: 'Name'),
          const SizedBox(height: CustomTheme.standardSeparation / 2),
          TextFormFieldCustom(controller: _descriptionController, label: 'Description'),
          const SizedBox(height: CustomTheme.standardSeparation / 2),
          TaskPriorityConfiguration(initialValue: priority, onUpdate: (newValue) => setState(() => priority = newValue)),
          const SizedBox(height: CustomTheme.standardSeparation / 2),
          TaskDurationConfiguration(
              initialValueMin: durationMin,
              initialValueMax: durationMax,
              onSave: (min, max) => setState(() {
                    durationMin = min;
                    durationMax = max;
                    print("Setting state of page details with $min and $max");
                  })),
          const SizedBox(height: CustomTheme.standardSeparation / 2),
          TaskCollaboratorsConfiguration(collaborators: collaborators, onSave: (collaborators) => setState ((){
            collaborators.removeWhere((element) => !collaborators.contains(element));
            collaborators.addAll(collaborators);
          })),

          const SizedBox(height: CustomTheme.standardSeparation * 5), // Space underneath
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
      durationMin: durationMin == null ? null : TemporalTime(DateTime.fromMillisecondsSinceEpoch(durationMin!.inMilliseconds)),
      durationMax: durationMax == null ? null : TemporalTime(DateTime.fromMillisecondsSinceEpoch(durationMax!.inMilliseconds)),
    );

    if (durationMin == null) {
      print("durationMin == null");
    }
    if (durationMax == null) {
      print("durationMax == null");
    }

    try {
      // to write data to DataStore, we simply pass an instance of a model to
      await Amplify.DataStore.save(newTask);
      Debug.log("Task saved: '${newTask}'");
      FlutterShortcuts.pop(context);
    } catch (e) {
      Debug.logError('An error occurred while saving Task: $e');
    }
  }

  void _setInitialCollaborators() async {
    Utils.getUserData().then((value) {
      Debug.log("Setting initial collaborators: " + value.user);
      setState(() {
        collaborators.add(value);
        //Debug.log("Total: " + collaborators.length.toString());
      });
    });
  }
}
