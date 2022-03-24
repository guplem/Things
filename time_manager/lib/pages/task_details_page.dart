import 'package:amplify_flutter/amplify_flutter.dart';
import 'package:flutter/material.dart';
import 'package:time_manager/models/ModelProvider.dart';
import 'package:time_manager/pages/section_title.dart';
import 'package:time_manager/poy/utils/debug.dart';
import 'package:time_manager/poy/utils/flutter_shortcuts.dart';
import 'package:time_manager/utils.dart';
import 'package:time_manager/widgets/card_custom.dart';
import 'package:time_manager/widgets/z_old/create_new_task.dart';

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
    _nameController.addListener(() {
      setState(() {});
    });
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
      body: Column(children: [
        const SizedBox(height: 20),
        Text(widget.task?.name ?? "Create a new task"),
        const SizedBox(height: 20),
        //Row(children: [SectionTitle("Name")]),
        CardCustom(
          child: Padding(
            padding: EdgeInsets.only(top: _nameController.text.isNotEmpty? 18 : 0),
            child: TextFormField(
              controller: _nameController,
              style: Theme.of(context).textTheme.bodyText1,
              decoration: InputDecoration(
                filled: true,
                labelText: 'Name',
                fillColor: Colors.transparent,
                floatingLabelStyle: Theme.of(context).textTheme.headline5!.copyWith(fontSize: Theme.of(context).textTheme.headline5!.fontSize! * 1.35),
                labelStyle: Theme.of(context).textTheme.headline5,
                contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 0),
                border: const OutlineInputBorder( borderSide: BorderSide.none /*tansparent border*/ ),
              ),
              maxLines: null,
            ),
          ),
          //padding: const EdgeInsets.only(left: 13, right: 13, top: 20),
        ),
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
    late Task newTask;
    if (widget.task == null) {
      newTask = Task(
        creator: Utils.userId,
        completed: false,
        name: name,
        description: description.isNotEmpty ? description : null,
        priority: 1,
      );
    } else {
      newTask = widget.task!.copyWith(
        name: name,
        description: description,
      );
    }

    try {
      // to write data to DataStore, we simply pass an instance of a model to
      await Amplify.DataStore.save(newTask);
      FlutterShortcuts.pop(context);
    } catch (e) {
      Debug.logError('An error occurred while saving Task: $e');
    }
  }
}
