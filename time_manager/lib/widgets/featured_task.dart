import 'package:flutter/material.dart';
import 'package:time_manager/managers/tasks_manager.dart';
import 'package:time_manager/models/Task.dart';

class FeaturedTask extends StatefulWidget {
  Task task;

  FeaturedTask({Key? key, required this.task}) : super(key: key);

  @override
  State<FeaturedTask> createState() => _FeaturedTaskState();
}

class _FeaturedTaskState extends State<FeaturedTask> {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MediaQuery.of(context).size.height,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            widget.task.name,
            style: Theme.of(context).textTheme.headline2?.copyWith(color: widget.task.isCurrentlyActiveTask()? Colors.green : Theme.of(context).highlightColor),
          ),
          const SizedBox(height: 30),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (!widget.task.isCurrentlyActiveTask()) IconButton(
                iconSize: 50,
                onPressed: () {},
                icon: const Icon(Icons.cancel_outlined),
              ),
              if (!widget.task.isCurrentlyActiveTask()) const SizedBox(width: 70),
              if (!widget.task.isCurrentlyActiveTask()) IconButton(
                iconSize: 50,
                onPressed: () => setState(() {
                  TaskManager.currentlyActiveTask = widget.task;
                }),
                icon: const Icon(Icons.whatshot_sharp),
              ),
              if (widget.task.isCurrentlyActiveTask()) IconButton(
                iconSize: 50,
                onPressed: () => setState(() {
                  TaskManager.currentlyActiveTask = null;
                }),
                icon: const Icon(Icons.pause),
              )
            ],
          )
        ],
      ),
    );
  }
}
