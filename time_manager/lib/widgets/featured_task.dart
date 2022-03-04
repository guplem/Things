import 'package:amplify_flutter/amplify_flutter.dart';
import 'package:flutter/material.dart';
import 'package:time_manager/managers/tasks_manager.dart';
import 'package:time_manager/models/Task.dart';
import 'package:time_manager/poy/debug.dart';
import 'package:time_manager/poy/full_screen_semi_opaque_dialog.dart';
import 'package:time_manager/poy/glass_morphism.dart';

class FeaturedTask extends StatefulWidget {
  Task task;

  FeaturedTask({Key? key, required this.task}) : super(key: key);

  @override
  State<FeaturedTask> createState() => _FeaturedTaskState();
}

class _FeaturedTaskState extends State<FeaturedTask> {
  bool paused = false;
  bool rejecting = false;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        SizedBox(
          height: MediaQuery.of(context).size.height,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15.0),
                child: Column(
                  children: [
                    Text(
                      widget.task.name,
                      style: Theme.of(context)
                          .textTheme
                          .headline3
                          ?.copyWith(color: widget.task.isCurrentlyActiveTask() ? (paused ? Colors.red : Colors.green) : Theme.of(context).highlightColor),
                    ),
                    const SizedBox(height: 5),
                    Padding(
                      padding: const EdgeInsets.only(right: 30.0),
                      child: Align(
                        alignment: Alignment.topRight,
                        child: Text(
                          widget.task.description != null ? widget.task.description! : "",
                          style: Theme.of(context).textTheme.caption,
                          textAlign: TextAlign.right,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 30),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (!widget.task.isCurrentlyActiveTask())
                    IconButton(
                      icon: const Icon(Icons.cancel_outlined),
                      onPressed: () => Navigator.of(context).push(
                        FullScreenSemiOpaqueDialog(
                          child: Center(
                            child: ElevatedButton(
                              onPressed: () => Navigator.of(context).pop(),
                              child: Text("Cancel"),
                            ),
                          ),
                        ),
                      ),
                      iconSize: 50,
                    ),
                  if (widget.task.isCurrentlyActiveTask() && paused)
                    IconButton(
                      icon: const Icon(Icons.stop),
                      onPressed: () => setState(() {
                        TasksManager.currentlyActiveTask = null;
                      }),
                      iconSize: 50,
                    ),
                  if (widget.task.isCurrentlyActiveTask() && !paused)
                    IconButton(
                      icon: const Icon(Icons.done),
                      onPressed: () async {
                        setState(() {
                          widget.task.setIsComplete(true);
                          TasksManager.currentlyActiveTask = null;
                        });
                      },
                      iconSize: 50,
                    ),
                  const SizedBox(width: 25),
                  if (widget.task.isCurrentlyActiveTask() && !paused)
                    IconButton(
                      icon: const Icon(Icons.pause),
                      onPressed: () => setState(() {
                        paused = true;
                      }),
                      iconSize: 50,
                    ),
                  if (!widget.task.isCurrentlyActiveTask())
                    IconButton(
                      icon: const Icon(Icons.whatshot_sharp),
                      onPressed: () => setState(() {
                        TasksManager.currentlyActiveTask = widget.task;
                        paused = false;
                      }),
                      iconSize: 50,
                    ),
                  if (widget.task.isCurrentlyActiveTask() && paused)
                    IconButton(
                      icon: const Icon(Icons.play_arrow),
                      onPressed: () => setState(() {
                        paused = false;
                      }),
                      iconSize: 50,
                    ),
                ],
              )
            ],
          ),
        ),
        if (rejecting)
          SizedBox(
            height: MediaQuery.of(context).size.height,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GlassMorphism(
                  child: SizedBox(
                    height: MediaQuery.of(context).size.height,
                    child: Center(
                      child: ElevatedButton(
                        onPressed: () => setState(() {
                          rejecting = false;
                        }),
                        child: Text("Cancel"),
                      ),
                    ),
                  ),
                )
              ],
            ),
          )
      ],
    );
  }
}
