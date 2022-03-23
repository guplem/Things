import 'package:flutter/material.dart';
import 'package:time_manager/widgets/ongoing_task.dart';

import '../models/ModelProvider.dart';

class OngoingTaskPage extends StatelessWidget {
  Task task;

  OngoingTaskPage({Key? key, required this.task}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 50),
          child: Hero(
            tag: "aaa",
            child: OngoingTask(task: task),
          ),
        ),
      ),
    );
  }
}
