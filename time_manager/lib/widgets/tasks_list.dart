import 'package:flutter/material.dart';
import 'package:time_manager/widgets/task_card.dart';

import '../models/ModelProvider.dart';

class TasksList extends StatelessWidget {
  final List<Task> task;

  TasksList({required this.task});

  @override
  Widget build(BuildContext context) {
    return task.isNotEmpty
        ? ListView(
            padding: const EdgeInsets.all(8),
            children: task.map((todo) => TaskCard(todo: todo)).toList(),
          )
        : const Center(
            child: Text('Tap button below to add a task!'),
          );
  }
}