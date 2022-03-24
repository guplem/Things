import 'package:amplify_flutter/amplify_flutter.dart';
import 'package:flutter/material.dart';
import 'package:time_manager/models/ModelProvider.dart';
import 'package:time_manager/poy/debug.dart';
import 'package:time_manager/poy/flutter_shortcuts.dart';
import 'package:time_manager/utils.dart';
import 'package:time_manager/widgets/card_custom.dart';
import 'package:time_manager/widgets/create_new_task.dart';

class TaskDetailsPage extends StatefulWidget {
  Task? task;

  TaskDetailsPage({Key? key, required this.task}) : super(key: key);

  @override
  State<TaskDetailsPage> createState() => _TaskDetailsPageState();
}

class _TaskDetailsPageState extends State<TaskDetailsPage> {
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();

  @override
  void initState() {
    _nameController.text = widget.task?.name ?? "";
    _descriptionController.text = widget.task?.description ?? "";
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
        title: const Text("Task Details"),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          _saveTask();
        },
        tooltip: 'Save the task',
        label: Row(
          children: const [Icon(Icons.save), Text('  Save ')], // Spaces for proper positioning of icon-text inside the button
        ),
      ),
      body: Column(children: [
        Text(widget.task?.name ?? "Create a new task"),
        const SizedBox(height: 20),
        TextFormField(controller: _nameController, decoration: const InputDecoration(filled: true, labelText: 'Name')),
        const SizedBox(height: 10),
        TextFormField(controller: _descriptionController, decoration: const InputDecoration(filled: true, labelText: 'Description'), maxLines: null),
        const SizedBox(height: 25),
      ]),
    );
  }

  Future<void> _saveTask() async {
    // get the current text field contents
    String name = _nameController.text;
    String description = _descriptionController.text;

    // create a new Task from the form values
    // `isComplete` is also required, but should start false in a new Task
    Task newTask = Task(
      creator: Utils.userId,
      name: name,
      description: description.isNotEmpty ? description : null,
      completed: false,
      priority: 1,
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
