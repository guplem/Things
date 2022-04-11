import 'package:amplify_flutter/amplify_flutter.dart';
import 'package:flutter/material.dart';
import 'package:time_manager/models/ModelProvider.dart';
import 'package:time_manager/theme/custom_theme.dart';
import 'package:time_manager/widgets/texts/section_title.dart';
import 'package:time_manager/widgets/tasks/configuration/task_participants_configuration.dart';
import 'package:time_manager/widgets/tasks/configuration/task_duration_configuration.dart';
import 'package:time_manager/widgets/tasks/configuration/task_priority_configuration.dart';
import 'package:time_manager/widgets/user_input/text_form_field_custom.dart';
import 'package:time_manager/poy/utils/debug.dart';
import 'package:time_manager/poy/utils/flutter_shortcuts.dart';
import 'package:time_manager/utils.dart';

class TaskDetailsPage extends StatefulWidget {
  Task task;
  UserData loggedUserData;
  Set<TaskParticipation> participants;
  bool isTaskCreation;

  TaskDetailsPage({Key? key, required this.task, required this.loggedUserData, required this.participants, this.isTaskCreation = false}) : super(key: key);

  @override
  State<TaskDetailsPage> createState() => _TaskDetailsPageState();
}

class _TaskDetailsPageState extends State<TaskDetailsPage> {
  late final isTaskCreation;

  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  late double priority;
  late Duration? durationMin, durationMax;

  @override
  void initState() {
    Debug.log("AT START OF INIT STATE ${widget.participants.length} participations have been found");

    _nameController.text = widget.task.name;
    _nameController.addListener(() => setState(() {}));
    _descriptionController.text = widget.task.description ?? taskDefaults.description;
    priority = widget.task.priority ?? taskDefaults.priority;
    durationMin = widget.task.durationMin != null ? Duration(milliseconds: widget.task.durationMin!.getDateTime().millisecondsSinceEpoch) : taskDefaults.durationMin;
    durationMax = widget.task.durationMax != null ? Duration(milliseconds: widget.task.durationMax!.getDateTime().millisecondsSinceEpoch) : taskDefaults.durationMin;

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
        title: SectionTitle((!widget.isTaskCreation) ? "Task Details" : "Create a new Task"),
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
          TaskParticipantsConfiguration(
              taskParticipants: widget.participants, // participations.map((e) => e.userData).toSet(),
              onSave: (newParticipants) => setState(() {
                    widget.participants = newParticipants
                        .map((e) => TaskParticipation(accepted: false, task: widget.task.id, user: e.user))
                        .toSet(); //newParticipants.map((e) => TaskUserData(userData: e, task: widget.task!)).toSet();
                  })),

          const SizedBox(height: CustomTheme.standardSeparation * 5), // Space underneath
        ],
      ),
    );
  }

  Future<void> _saveTask() async {
    // create a new Task from the form values
    // `isComplete` is also required, but should start false in a new Task
    late Task newTask = widget.task.copyWith(
      name: _nameController.text,
      description: _descriptionController.text.isNotEmpty ? _descriptionController.text : taskDefaults.description_DB,
      priority: priority,
      durationMin: durationMin == null ? taskDefaults.durationMin_DB : TemporalTime(DateTime.fromMillisecondsSinceEpoch(durationMin!.inMilliseconds)),
      durationMax: durationMax == null ? taskDefaults.durationMax_DB : TemporalTime(DateTime.fromMillisecondsSinceEpoch(durationMax!.inMilliseconds)),
    );

    Debug.log("SAVING WITH ${widget.participants.length} COLLABORATORS");

    try {
      // to write data to DataStore, we simply pass an instance of a model to
      await Amplify.DataStore.save(newTask);
      Debug.log("Task saved: '${newTask}'");

      List<TaskParticipation> onlineParticipants = await Amplify.DataStore.query(TaskParticipation.classType, where: TaskParticipation.TASK.eq(widget.task.id));
      onlineParticipants.removeWhere((element) => widget.participants.contains(element));
      onlineParticipants.forEach((participant) async {
        await Amplify.DataStore.delete(participant);
        Debug.log("participant deleted: '${participant}'");
      });
      widget.participants.forEach((participant) async {
        await Amplify.DataStore.save(participant);
        Debug.log("participant saved: '${participant}'");
      });

      FlutterShortcuts.pop(context);
    } catch (e) {
      Debug.logError('An error occurred while saving Task: $e');
    }
  }
}
