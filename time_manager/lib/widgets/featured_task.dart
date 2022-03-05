import 'dart:async';
import 'dart:math';

import 'package:amplify_datastore/amplify_datastore.dart';
import 'package:amplify_flutter/amplify_flutter.dart';
import 'package:flutter/material.dart';
import 'package:time_manager/managers/tasks_manager.dart';
import 'package:time_manager/managers/user_data_manager.dart';
import 'package:time_manager/models/ModelProvider.dart';
import 'package:time_manager/models/Task.dart';
import 'package:time_manager/pages/rejection_page.dart';
import 'package:time_manager/poy/debug.dart';
import 'package:time_manager/poy/flutter_shortcuts.dart';
import 'package:time_manager/poy/full_screen_glass_morphism_dialog.dart';
import 'package:time_manager/poy/full_screen_semi_opaque_dialog.dart';
import 'package:time_manager/poy/blur_effect.dart';
import 'package:time_manager/utils.dart';

class FeaturedTask extends StatefulWidget {
  FeaturedTask({Key? key}) : super(key: key);

  @override
  State<FeaturedTask> createState() => _FeaturedTaskState();
}

class _FeaturedTaskState extends State<FeaturedTask> {
  bool paused = false;
  bool _isLoading = true;
  UserData? userData;

  late StreamSubscription<QuerySnapshot<UserData>> _subscription;

  @override
  void initState() {
    _subscription = Amplify.DataStore.observeQuery(
      UserData.classType,
      where: UserData.USER.eq(Utils.userId),
    ).listen((QuerySnapshot<UserData> snapshot) {
      //List<Task> possibleTasks = Amplify.DataStore.query(Task.classType, where: Task.ID.eq(snapshot.items.first.activeTaskId));
      setState(() {
        // if (possibleTasks.isNotEmpty) {
        //   task = possibleTasks.first;
        // }
        //task = snapshot.items.first.activeTask;

        //taskId = (snapshot.items.first.activeTaskId != null) ? snapshot.items.first.activeTaskId! : "";

        userData = snapshot.items.first;

        if (_isLoading) _isLoading = false;
      });
    });

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MediaQuery.of(context).size.height,
      child: Builder(
        builder: (context) {
          if (userData == null) {
            return const Center(child: CircularProgressIndicator());
          }
          return FutureBuilder<List<Task>>(
            future: Amplify.DataStore.query(Task.classType, where: Task.ID.eq(userData!.selectedTaskId)),
            builder: (context, snapshot) {
              return (userData!.selectedTaskId == "" || !snapshot.hasData || snapshot.data!.isEmpty) ?
                      Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                          const Text("No active task"),
                          const SizedBox(height: 15),
                          ElevatedButton(
                              child: const Text("Give me a task!"),
                              onPressed: () async {
                                List<Task> possibleTasks = await Amplify.DataStore.query(Task.classType, where: Task.CREATOR.eq(Utils.userId).and(Task.COMPLETED.eq(false)));
                                Task selectedTask = possibleTasks.elementAt((Random()).nextInt(possibleTasks.length));
                                List<UserData> userData = await Amplify.DataStore.query(UserData.classType, where: UserData.USER.eq(Utils.userId));
                                userData.first.setCurrentlyActiveTask(id: selectedTask.id);
                              }),
                        ])
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 15.0),
                          child: Column(
                            children: [
                              Text(
                                snapshot.data!.first.name,
                                style: Theme.of(context)
                                    .textTheme
                                    .headline3
                                    ?.copyWith(color: (userData!.selectedTaskOngoing != null && userData!.selectedTaskOngoing!) ? (paused ? Colors.red : Colors.green) : Theme.of(context).highlightColor),
                              ),
                              const SizedBox(height: 5),
                              Padding(
                                padding: const EdgeInsets.only(right: 30.0),
                                child: Align(
                                  alignment: Alignment.topRight,
                                  child: Text(
                                    snapshot.data!.first.description != null ? snapshot.data!.first.description! : "",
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
                            if (!(userData!.selectedTaskOngoing != null && userData!.selectedTaskOngoing!))
                              IconButton(
                                icon: const Icon(Icons.cancel_outlined),
                                onPressed: () => FlutterShortcuts.pushPage(context, const RejectionPage()),
                                iconSize: 50,
                              ),
                            if ((userData!.selectedTaskOngoing != null && userData!.selectedTaskOngoing!) && paused)
                              IconButton(
                                icon: const Icon(Icons.stop),
                                onPressed: () => setState(() {
                                  userData!.setCurrentlyActiveTask(id: "");
                                }),
                                iconSize: 50,
                              ),
                            if ((userData!.selectedTaskOngoing != null && userData!.selectedTaskOngoing!) && !paused)
                              IconButton(
                                icon: const Icon(Icons.done),
                                onPressed: () async {
                                  setState(() {
                                    snapshot.data!.first.setIsComplete(true);
                                    userData!.setCurrentlyActiveTask(id: "");
                                  });
                                },
                                iconSize: 50,
                              ),
                            const SizedBox(width: 25),
                            if ((userData!.selectedTaskOngoing != null && userData!.selectedTaskOngoing!) && !paused)
                              IconButton(
                                icon: const Icon(Icons.pause),
                                onPressed: () => setState(() {
                                  paused = true;
                                }),
                                iconSize: 50,
                              ),
                            if (!(userData!.selectedTaskOngoing != null && userData!.selectedTaskOngoing!))
                              IconButton(
                                icon: const Icon(Icons.whatshot_sharp),
                                onPressed: () => setState(() {
                                  userData!.setCurrentlyActiveTask(id: snapshot.data!.first.id);
                                  paused = false;
                                }),
                                iconSize: 50,
                              ),
                            if ((userData!.selectedTaskOngoing != null && userData!.selectedTaskOngoing!) && paused)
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
                    );
            }
          );
        }
      ),
    );
  }
}
