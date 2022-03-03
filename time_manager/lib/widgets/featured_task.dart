import 'package:flutter/material.dart';
import 'package:time_manager/models/Task.dart';

class FeaturedTask extends StatelessWidget {
  Task task;

  FeaturedTask({Key? key, required this.task}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MediaQuery.of(context).size.height,
      child: Center(child: Text(task.name, style: Theme.of(context).textTheme.headline2,)),
    );
  }
}