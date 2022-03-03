import 'package:amplify_flutter/amplify_flutter.dart';
import 'package:flutter/material.dart';
import 'package:time_manager/poy/flutter_shortcuts.dart';

import '../models/ModelProvider.dart';

class TaskCard extends StatelessWidget {
  final double iconSize = 24.0;
  final Task todo;

  TaskCard({required this.todo});

  void _deleteTask(BuildContext context) async {
    try {
      // to delete data from DataStore, we pass the model instance to
      // Amplify.DataStore.delete()
      await Amplify.DataStore.delete(todo);
    } catch (e) {
      print('An error occurred while deleting Task: $e');
    }
  }

  Future<void> _toggleIsComplete() async {
    // copy the Task we wish to update, but with updated properties
    Task updatedTask = todo.copyWith(completed: !todo.completed);
    try {
      // to update data in DataStore, we again pass an instance of a model to
      // Amplify.DataStore.save()
      await Amplify.DataStore.save(updatedTask);
    } catch (e) {
      print('An error occurred while saving Task: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: () {
          _toggleIsComplete();
        },
        onLongPress: () {
          FlutterShortcuts.showAlertDialog(context, 'Do you want to delete the task "${todo.name}"?', actions: {"Cancel" : null, "Ok": () => _deleteTask(context)});
        },
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(todo.name, style: Theme.of(context).textTheme.headline6),
                  const SizedBox(height: 5),
                  Text(todo.description ?? 'No description'),
                ],
              ),
            ),
            const SizedBox(width: 5),
            Icon(todo.completed ? Icons.check_box : Icons.check_box_outline_blank, size: iconSize),
          ]),
        ),
      ),
    );
  }
}
