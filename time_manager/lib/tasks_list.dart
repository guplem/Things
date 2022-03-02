import 'package:flutter/material.dart';
import 'package:time_manager/task_card.dart';

import 'models/ModelProvider.dart';

class TasksList extends StatelessWidget {
  final List<Task> task;

  TasksList({required this.task});

  @override
  Widget build(BuildContext context) {
    return task.length >= 1
        ? ListView(
        padding: EdgeInsets.all(8),
        children: task.map((todo) => TaskCard(todo: todo)).toList())
        : Center(child: Text('Tap button below to add a todo!'));
  }
}