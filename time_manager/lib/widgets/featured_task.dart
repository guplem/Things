import 'dart:async';
import 'dart:math';

import 'package:amplify_datastore/amplify_datastore.dart';
import 'package:amplify_flutter/amplify_flutter.dart';
import 'package:flutter/material.dart';
import 'package:time_manager/models/ModelProvider.dart';
import 'package:time_manager/pages/rejection_page.dart';
import 'package:time_manager/poy/debug.dart';
import 'package:time_manager/poy/flutter_shortcuts.dart';
import 'package:time_manager/utils.dart';

class FeaturedTask extends StatefulWidget {
  FeaturedTask({Key? key}) : super(key: key);

  @override
  State<FeaturedTask> createState() => _FeaturedTaskState();
}

class _FeaturedTaskState extends State<FeaturedTask> {
  bool _isLoading = true;
  UserData? userData;

  late StreamSubscription<QuerySnapshot<UserData>> _subscription;

  @override
  void initState() {
    _subscription = Amplify.DataStore.observeQuery(
      UserData.classType,
      where: UserData.USER.eq(Utils.userId),
    ).listen((QuerySnapshot<UserData> snapshot) {
      setState(() {
        userData = snapshot.items.first;
        if (snapshot.items.length > 1) Debug.logError("More than one (${snapshot.items.length}) userData entry found for the user '${Utils.userId}'");
        if (_isLoading) _isLoading = false;
      });
    });

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: MediaQuery.of(context).size.height,
      child: Builder(builder: (context) {
        if (userData == null) {
          return const Center(child: CircularProgressIndicator());
        }
        return FutureBuilder<List<Task>>(
            future: Amplify.DataStore.query(Task.classType, where: Task.ID.eq(userData!.selectedTaskId)),
            builder: (context, snapshotTask) {
              return (userData!.selectedTaskId == "" || !snapshotTask.hasData || snapshotTask.data!.isEmpty)
                  ? Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      const Text("No active task"),
                      const SizedBox(height: 15),
                      ElevatedButton(
                          child: const Text("Give me a task!"),
                          onPressed: () async {
                            List<Task> possibleTasks = await Amplify.DataStore.query(
                              Task.classType,
                              where: Task.CREATOR.eq(Utils.userId).and(Task.COMPLETED.eq(false)),
                              sortBy: [Task.LASTREJECTION.ascending()],
                            );
                            Task selectedTask = possibleTasks.first;
                            UserData userData = await Utils.getUserData();
                            Amplify.DataStore.save(userData.copyWith(selectedTaskId: selectedTask.id));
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
                                snapshotTask.data!.first.name,
                                style: Theme.of(context).textTheme.headline3?.copyWith(
                                    color: (userData!.selectedTaskOngoing != null && userData!.selectedTaskOngoing!)
                                        ? Theme.of(context).colorScheme.secondary
                                        : Theme.of(context).colorScheme.primary),
                              ),
                              const SizedBox(height: 5),
                              Padding(
                                padding: const EdgeInsets.only(right: 30.0),
                                child: Align(
                                  alignment: Alignment.topRight,
                                  child: Text(
                                    snapshotTask.data!.first.description != null ? snapshotTask.data!.first.description! : "",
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
                                onPressed: () => FlutterShortcuts.pushPage(
                                    context,
                                    RejectionPage(
                                      task: snapshotTask.data!.first,
                                    )),
                                iconSize: 50,
                              ),
                            if ((userData!.selectedTaskOngoing != null && userData!.selectedTaskOngoing!))
                              IconButton(
                                icon: const Icon(Icons.done),
                                onPressed: () async {
                                  setState(() {
                                    Amplify.DataStore.save(snapshotTask.data!.first.copyWith(completed: true));
                                    Amplify.DataStore.save(userData!.copyWith(selectedTaskId: "", selectedTaskOngoing: false));
                                  });
                                },
                                iconSize: 50,
                              ),
                            const SizedBox(width: 25),
                            if ((userData!.selectedTaskOngoing != null && userData!.selectedTaskOngoing!))
                              IconButton(
                                icon: const Icon(Icons.pause),
                                onPressed: () => setState(() {
                                  Amplify.DataStore.save(userData!.copyWith(selectedTaskOngoing: false));
                                }),
                                iconSize: 50,
                              ),
                            if (!(userData!.selectedTaskOngoing != null && userData!.selectedTaskOngoing!))
                              IconButton(
                                icon: const Icon(Icons.whatshot_sharp),
                                onPressed: () => setState(() {
                                  Amplify.DataStore.save(userData!.copyWith(selectedTaskOngoing: true));
                                }),
                                iconSize: 50,
                              ),
                          ],
                        )
                      ],
                    );
            });
      }),
    );
  }
}
