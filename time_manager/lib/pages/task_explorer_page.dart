// dart async library we will refer to when setting up real time updates
import 'dart:async';

import 'package:amplify_auth_cognito/amplify_auth_cognito.dart';
import 'package:amplify_datastore/amplify_datastore.dart';
import 'package:amplify_flutter/amplify_flutter.dart';
import 'package:flutter/material.dart';
import 'package:time_manager/pages/notifications_page.dart';
import 'package:time_manager/pages/settings_page.dart';
import 'package:time_manager/poy/utils/flutter_shortcuts.dart';
import 'package:time_manager/widgets/section_title.dart';
import 'package:time_manager/widgets/section_title_padded.dart';
import 'package:time_manager/pages/task_details_page.dart';
import 'package:time_manager/poy/extensions/iterable_extensions.dart';
import 'package:time_manager/poy/utils/debug.dart';
import 'package:time_manager/utils.dart';
import 'package:time_manager/widgets/expandable_card_custom.dart';
import 'package:time_manager/widgets/session_info.dart';
import 'package:time_manager/widgets/tasks/task_card.dart';
import 'package:time_manager/widgets/tasks/task_featured.dart';
import 'package:time_manager/widgets/tasks/task_not_selected.dart';
import 'package:time_manager/widgets/tasks/task_ongoing.dart';

import '../models/ModelProvider.dart';

class TaskExplorerPage extends StatefulWidget {
  @override
  _TaskExplorerPageState createState() => _TaskExplorerPageState();
}

class _TaskExplorerPageState extends State<TaskExplorerPage> {
  // subscription of Task QuerySnapshots - to be initialized at runtime
  late StreamSubscription<QuerySnapshot<Task>> _allTasksSubscription;
  late StreamSubscription<QuerySnapshot<UserData>> _userDataSubscription;
  late StreamSubscription<QuerySnapshot<TaskParticipation>> _taskParticipationSubscription;

  // loading ui state - initially set to a loading state
  bool _isLoadingTasks = true;
  bool _isLoadingUserData = true;
  bool _isLoadingTaskParticipations = true;

  // list of Tasks - initially empty
  List<Task> _tasks = [];
  UserData? _userData;
  List<TaskParticipation> _taskParticipations = [];

  @override
  void initState() {
    // Query and Observe updates to Task models. DataStore.observeQuery() will
    // emit an initial QuerySnapshot with a list of Task models in the local store,
    // and will emit subsequent snapshots as updates are made
    //
    // each time a snapshot is received, the following will happen:
    // _isLoading is set to false if it is not already false
    // _task is set to the value in the latest snapshot
    _allTasksSubscription = Amplify.DataStore.observeQuery(
      Task.classType,
      where: Task.CREATOR.eq(Utils.user),
      sortBy: [
        Task.COMPLETED.ascending(),
        Task.LASTREJECTION.ascending(),
      ],
    ).listen((QuerySnapshot<Task> snapshot) {
      setState(() {
        if (_isLoadingTasks) _isLoadingTasks = false;
        _tasks = snapshot.items;
      });
    });

    _userDataSubscription = Amplify.DataStore.observeQuery(
      UserData.classType,
      where: UserData.USER.eq(Utils.user),
    ).listen((QuerySnapshot<UserData> snapshot) {
      setState(() {
        if (snapshot.items.isNotEmpty) {
          _userData = snapshot.items.first;
        }
        if (snapshot.items.length > 1) Debug.logError("More than one (${snapshot.items.length}) userData entry found for the user '${Utils.user}'");
        if (_isLoadingUserData) _isLoadingUserData = false;
      });
    });

    _taskParticipationSubscription = Amplify.DataStore.observeQuery(
      TaskParticipation.classType,
      where: TaskParticipation.USER.eq(Utils.user),
    ).listen((QuerySnapshot<TaskParticipation> snapshot) {
      setState(() {
        if (_isLoadingTaskParticipations) _isLoadingTaskParticipations = false;
        _taskParticipations = snapshot.items;
      });
    });

    super.initState();
  }

  @override
  void dispose() {
    _allTasksSubscription.cancel();
    _userDataSubscription.cancel();
    _taskParticipationSubscription.cancel();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    int additionalItems = 4;

    return Scaffold(
      body: _isLoadingTasks
          ? const Center(child: CircularProgressIndicator())
          : (_tasks.isNotEmpty
              ? SafeArea(
                  child: NestedScrollView(
                    floatHeaderSlivers: true,
                    headerSliverBuilder: (context, innerBoxIsScrolled) {
                      return [
                        SliverAppBar(
                          floating: true,
                          snap: true,
                          title: const SectionTitle("Task and Time Manager"),
                          centerTitle: true,
                          actions: [
                            IconButton(onPressed: () => FlutterShortcuts.pushPage(context, SettingsPage()), icon: const Icon(Icons.settings)),
                            //IconButton(icon: const Icon(Icons.notifications), onPressed: () => {}),
                          ],
                          leading: Builder(
                            builder: (context) {
                              var notAccepted = _taskParticipations.where((element) => !element.accepted);
                              return IconButton(icon: Icon(notAccepted.isEmpty ? Icons.notifications_none : Icons.notification_important), onPressed: () => FlutterShortcuts.pushPage(context, NotificationsPage(notAccepted)));
                            }
                          ),
                          // FutureBuilder<List<TaskParticipation>>(
                          //   future: Amplify.DataStore.query(TaskParticipation.classType, where: TaskParticipation.USER.eq(Utils.user)),
                          //   builder: (context, snapshot) {
                          //     Debug.log("NOTIFICATIONS: ${snapshot.data?.length ?? -1}");
                          //     return IconButton(icon: Icon(snapshot.data == null || snapshot.data!.isEmpty ? Icons.notifications_none : Icons.notification_important), onPressed: () => {});
                          //   }
                          // ),
                        )
                      ];
                    },
                    body: ListView.builder(
                      physics: const BouncingScrollPhysics(),
                      itemCount: _tasks.length + additionalItems,
                      itemBuilder: (context, index) {
                        switch (index) {
                          case 0:
                            return _userData == null ? const SizedBox.shrink() : SessionInfo(userData: _userData!);
                          case 1:
                            return const SectionTitlePadded("Featured Task");
                          case 2:
                            if (_userData!.selectedTaskId == null || _userData!.selectedTaskId == "") {
                              return const TaskNotSelected();
                            }
                            Task? featuredTask;
                            return FutureBuilder<List<Task>>(
                                future: Amplify.DataStore.query(Task.classType, where: Task.ID.eq(_userData!.selectedTaskId)),
                                builder: (context, snapshotFeaturedTask) {
                                  if (snapshotFeaturedTask.connectionState == ConnectionState.done) {
                                    if (snapshotFeaturedTask.hasData) {
                                      featuredTask = snapshotFeaturedTask.data!.first;
                                    }
                                  } else if (snapshotFeaturedTask.connectionState == ConnectionState.active ||
                                      snapshotFeaturedTask.connectionState == ConnectionState.waiting) {
                                    Task? cachedFeaturedTask = _tasks.firstWhereOrNull((p0) => p0.id == _userData!.selectedTaskId);
                                    if (cachedFeaturedTask != null) {
                                      featuredTask = cachedFeaturedTask;
                                    }
                                    if (featuredTask == null) {
                                      return const Center(child: Text("Featured task loading..."));
                                    }
                                  }
                                  if (featuredTask != null) {
                                    bool isExpanded = _userData!.selectedTaskOngoing ?? false;
                                    return ExpandableCardCustom(
                                      isExpanded: isExpanded,
                                      child: TaskFeatured(task: featuredTask!),
                                      expandedChild: TaskOngoing(task: featuredTask!),
                                      collapsedHeight: 300,
                                      expandedHeight: MediaQuery.of(context).size.height * 0.75,
                                    );
                                  }
                                  return const Center(child: Text("Something went wrong"));
                                });
                          case 3:
                            return const SectionTitlePadded("All Tasks");

                          default:
                            return TaskCard(task: _tasks.elementAt(index - additionalItems));
                        }
                      },
                    ),
                  ),
                )
              : const Center(child: Text('Tap button below to add a task!'))),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          UserData loggedUserData = _userData ?? await Utils.getUserData();
          Task task = Utils.getNewTask();
          Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => TaskDetailsPage(
                      task: task,
                      isTaskCreation: true,
                      loggedUserData: loggedUserData,
                      participants: {TaskParticipation(accepted: true, user: loggedUserData.user, task: task.id)})));
        },
        tooltip: 'Open the page to create a new task',
        label: Row(
          children: const [Icon(Icons.add), Text('Add task')],
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}
