// dart async library we will refer to when setting up real time updates
import 'dart:async';
import 'package:amplify_auth_cognito/amplify_auth_cognito.dart';
import 'package:amplify_datastore/amplify_datastore.dart';
import 'package:amplify_flutter/amplify_flutter.dart';
import 'package:flutter/material.dart';
import 'package:time_manager/pages/add_task_page.dart';
import 'package:time_manager/main.dart';
import 'package:time_manager/poy/debug.dart';
import 'package:time_manager/utils.dart';
import 'package:time_manager/widgets/tasks_list.dart';

// amplify configuration and models that should have been generated for you
import '../amplifyconfiguration.dart';
import '../models/ModelProvider.dart';

class TaskExplorerPage extends StatefulWidget {
  @override
  _TaskExplorerPageState createState() => _TaskExplorerPageState();
}

class _TaskExplorerPageState extends State<TaskExplorerPage> {
  // subscription of Task QuerySnapshots - to be initialized at runtime
  late StreamSubscription<QuerySnapshot<Task>> _subscription;

  // loading ui state - initially set to a loading state
  bool _isLoading = true;

  // list of Tasks - initially empty
  List<Task> _task = [];

  @override
  void initState() {
    // Query and Observe updates to Task models. DataStore.observeQuery() will
    // emit an initial QuerySnapshot with a list of Task models in the local store,
    // and will emit subsequent snapshots as updates are made
    //
    // each time a snapshot is received, the following will happen:
    // _isLoading is set to false if it is not already false
    // _task is set to the value in the latest snapshot
    _subscription = Amplify.DataStore.observeQuery(
      Task.classType,
      where: Task.CREATOR.eq(Utils.userId),
    ).listen((QuerySnapshot<Task> snapshot) {
      setState(() {
        if (_isLoading) _isLoading = false;
        _task = snapshot.items;
      });
    });

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tasks explorer'),
        actions: [
          IconButton(
            icon: const Icon(Icons.sync),
            tooltip: 'Clear local data',
            onPressed: () async {
              await Amplify.DataStore.clear();
            },
          ),
          /* // TODO: Logout
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Clear local data',
            onPressed: () async {
              try {
                await Amplify.Auth.signOut();
              } on AuthException catch (e) {
                Debug.logError(e.message);
              }
            },
          )
          */
        ],
      ),
      body: _isLoading ? const Center(child: CircularProgressIndicator()) : TasksList(task: _task),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(context, MaterialPageRoute(builder: (context) => AddTaskPage()));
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
