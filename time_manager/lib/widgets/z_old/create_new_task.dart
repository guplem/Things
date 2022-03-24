import 'package:amplify_flutter/amplify_flutter.dart';
import 'package:flutter/material.dart';
import 'package:time_manager/poy/utils/debug.dart';
import 'package:time_manager/utils.dart';
import 'package:time_manager/widgets/elevated_button_custom.dart';

import '../../models/ModelProvider.dart';

class CreateNewTask extends StatefulWidget {

  @override
  _CreateNewTask createState() => _CreateNewTask();

  CreateNewTask({Key? key}) : super(key: key);
}

class _CreateNewTask extends State<CreateNewTask> {
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  // Future<void> _saveTask() async {
  //   // get the current text field contents
  //   String name = _nameController.text;
  //   String description = _descriptionController.text;
  //
  //   // create a new Task from the form values
  //   // `isComplete` is also required, but should start false in a new Task
  //   Task newTask = Task(
  //     creator: Utils.userId,
  //     name: name,
  //     description: description.isNotEmpty ? description : null,
  //     completed: false,
  //     priority: 1,
  //   );
  //
  //   try {
  //     // to write data to DataStore, we simply pass an instance of a model to
  //     // Amplify.DataStore.save()
  //     await Amplify.DataStore.save(newTask);
  //     widget.functionToCallOnceCompleted(newTask);
  //   } catch (e) {
  //     Debug.logError('An error occurred while saving Task: $e');
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    return Container(
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 10,),
              TextFormField(controller: _nameController, decoration: const InputDecoration(filled: true, labelText: 'Name')),
              const SizedBox(height: 10,),
              TextFormField(controller: _descriptionController, decoration: const InputDecoration(filled: true, labelText: 'Description'), maxLines: null, ),
              const SizedBox(height: 25,),
              // Row(
              //   children: [
              //     const Spacer(),
              //     ElevatedButtonCustom(onPressed: _saveTask, child: const Text('Save')),
              //   ],
              // )
            ],
          ),
        ),
      ),
    );
  }
}
