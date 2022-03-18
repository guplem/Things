import 'dart:async';
import 'dart:math';

import 'package:amplify_datastore/amplify_datastore.dart';
import 'package:amplify_flutter/amplify_flutter.dart';
import 'package:flutter/material.dart';
import 'package:time_manager/models/ModelProvider.dart';
import 'package:time_manager/pages/rejection_page.dart';
import 'package:time_manager/poy/debug.dart';
import 'package:time_manager/poy/flutter_shortcuts.dart';
import 'package:time_manager/poy/string_extensions.dart';
import 'package:time_manager/utils.dart';
import 'package:time_manager/widgets/card_custom.dart';
import 'package:time_manager/widgets/no_selected_task.dart';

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
        if (snapshot.items.isNotEmpty) {
          userData = snapshot.items.first;
        }
        if (snapshot.items.length > 1) Debug.logError("More than one (${snapshot.items.length}) userData entry found for the user '${Utils.userId}'");
        if (_isLoading) _isLoading = false;
      });
    });

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return CardCustom(
      child: SizedBox(
        height: 300, //MediaQuery.of(context).size.height,
        child: Padding(
          padding: const EdgeInsets.all(15.0),
          child: Builder(builder: (context) {
            if (_isLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (userData == null) {
              return const NoSelectedTask();
            } else /*if (userData != null)*/ {
              return FutureBuilder<List<Task>>(
                  future: Amplify.DataStore.query(Task.classType, where: Task.ID.eq(userData!.selectedTaskId)),
                  builder: (context, snapshotTask) {
                    return (userData!.selectedTaskId == "" || !snapshotTask.hasData || snapshotTask.data!.isEmpty)
                        ? const NoSelectedTask()
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Align(
                                alignment: Alignment.centerRight,
                                child: IconButton(
                                  padding: EdgeInsets.zero, // To remove the default padding
                                  constraints: BoxConstraints(), // To remove the default padding
                                  icon: Icon(Icons.close),
                                  onPressed: () => FlutterShortcuts.pushPage(
                                      context,
                                      RejectionPage(
                                        task: snapshotTask.data!.first,
                                      )),
                                ),
                              ),
                              Text(
                                snapshotTask.data!.first.name.capitalize(),
                                style: Theme.of(context).textTheme.headline4?.copyWith(
                                    color: (userData!.selectedTaskOngoing != null && userData!.selectedTaskOngoing!)
                                        ? Theme.of(context).colorScheme.secondary
                                        : Theme.of(context).colorScheme.primary),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                snapshotTask.data!.first.description != null ? snapshotTask.data!.first.description! : "",
                                style: Theme.of(context).textTheme.subtitle1,
                              ),
                              const Spacer(),
                              Align(
                                alignment: Alignment.centerRight,
                                child: ElevatedButton(
                                    onPressed: () => setState(() {
                                          Amplify.DataStore.save(userData!.copyWith(selectedTaskOngoing: true));
                                        }),
                                    child: Text("Start")),
                              ),
                              // Row(
                              //   children: [
                              //     if (!(userData!.selectedTaskOngoing != null && userData!.selectedTaskOngoing!))
                              //       IconButton(
                              //         icon: const Icon(Icons.cancel_outlined),
                              //         onPressed: () => FlutterShortcuts.pushPage(
                              //             context,
                              //             RejectionPage(
                              //               task: snapshotTask.data!.first,
                              //             )),
                              //         iconSize: 50,
                              //       ),
                              //     if ((userData!.selectedTaskOngoing != null && userData!.selectedTaskOngoing!))
                              //       IconButton(
                              //         icon: const Icon(Icons.done),
                              //         onPressed: () async {
                              //           setState(() {
                              //             Amplify.DataStore.save(snapshotTask.data!.first.copyWith(completed: true));
                              //             Amplify.DataStore.save(userData!.copyWith(selectedTaskId: "", selectedTaskOngoing: false));
                              //           });
                              //         },
                              //         iconSize: 50,
                              //       ),
                              //     const SizedBox(width: 25),
                              //     if ((userData!.selectedTaskOngoing != null && userData!.selectedTaskOngoing!))
                              //       IconButton(
                              //         icon: const Icon(Icons.pause),
                              //         onPressed: () => setState(() {
                              //           Amplify.DataStore.save(userData!.copyWith(selectedTaskOngoing: false));
                              //         }),
                              //         iconSize: 50,
                              //       ),
                              //     if (!(userData!.selectedTaskOngoing != null && userData!.selectedTaskOngoing!))
                              //       IconButton(
                              //         icon: const Icon(Icons.whatshot_sharp),
                              //         onPressed: () => setState(() {
                              //           Amplify.DataStore.save(userData!.copyWith(selectedTaskOngoing: true));
                              //         }),
                              //         iconSize: 50,
                              //       ),
                              //   ],
                              // )
                            ],
                          );
                  });
            }
          }),
        ),
      ),
    );
  }
}
