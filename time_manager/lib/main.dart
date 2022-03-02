// dart async library we will refer to when setting up real time updates
import 'dart:async';
// flutter and ui libraries
import 'package:flutter/material.dart';
// amplify packages we will need to use
import 'package:amplify_flutter/amplify_flutter.dart';
import 'package:amplify_datastore/amplify_datastore.dart';
import 'package:amplify_api/amplify_api.dart';
import 'package:amplify_auth_cognito/amplify_auth_cognito.dart';
import 'package:amplify_authenticator/amplify_authenticator.dart';
// amplify configuration and models that should have been generated for you
import 'amplifyconfiguration.dart';
import 'models/ModelProvider.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatefulWidget {
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {

  // amplify plugins
  final AmplifyDataStore _dataStorePlugin = AmplifyDataStore(modelProvider: ModelProvider.instance);
  final AmplifyAPI _apiPlugin = AmplifyAPI();
  final AmplifyAuthCognito _authPlugin = AmplifyAuthCognito();

  @override
  void initState() {
    // kick off app initialization
    _initializeApp();

    super.initState();
  }

  @override
  void dispose() {
    // to be filled in a later step
    super.dispose();
  }

  Future<void> _initializeApp() async {
    // configure Amplify
    await _configureAmplify();
  }

  Future<void> _configureAmplify() async {
    try {

      // add Amplify plugins
      await Amplify.addPlugins([_dataStorePlugin, _apiPlugin, _authPlugin]);

      // configure Amplify
      // note that Amplify cannot be configured more than once!
      // During hot reload, depending on how and when you are calling Amplify.configure, you may wish to check whether or not Amplify has already been configured using Amplify.isConfigured because it should not be configured more than once.
      await Amplify.configure(amplifyconfig);
    } catch (e) {

      // error handling can be improved for sure!
      // but this will be sufficient for the purposes of this tutorial
      print('An error occurred while configuring Amplify: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Authenticator(
      child: MaterialApp(
        builder: Authenticator.builder(),
        home: TasksPage(),
      ),
    );
  }
}

class TasksPage extends StatefulWidget {
  @override
  _TasksPageState createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {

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
    _subscription = Amplify.DataStore.observeQuery(Task.classType)
        .listen((QuerySnapshot<Task> snapshot) {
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
          title: Text('My Task List'),
        ),
        body: _isLoading
            ? Center(child: CircularProgressIndicator())
            : TasksList(task: _task),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => AddTaskForm()),
            );
          },
          tooltip: 'Add Task',
          label: Row(
            children: [Icon(Icons.add), Text('Add todo')],
          ),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      );
  }
}

class TasksList extends StatelessWidget {
  final List<Task> task;

  TasksList({required this.task});

  @override
  Widget build(BuildContext context) {
    return task.length >= 1
        ? ListView(
        padding: EdgeInsets.all(8),
        children: task.map((todo) => TaskItem(todo: todo)).toList())
        : Center(child: Text('Tap button below to add a todo!'));
  }
}

class TaskItem extends StatelessWidget {
  final double iconSize = 24.0;
  final Task todo;

  TaskItem({required this.todo});

  void _deleteTask(BuildContext context) async {
    try {
      // to delete data from DataStore, we pass the model instance to
      // Amplify.DataStore.delete()
      await Amplify.DataStore.delete(todo);
    } catch (e) {
      print('An error occurred while deleting Task: $e');
    }
  }

  Future<void> _toggleIsComplete() async {

    // copy the Task we wish to update, but with updated properties
    Task updatedTask = todo.copyWith(completed: !todo.completed);
    try {

      // to update data in DataStore, we again pass an instance of a model to
      // Amplify.DataStore.save()
      await Amplify.DataStore.save(updatedTask);
    } catch (e) {
      print('An error occurred while saving Task: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: () {
          _toggleIsComplete();
        },
        onLongPress: () {
          _deleteTask(context);
        },
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Row(children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(todo.name,
                      style:
                      TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  Text(todo.description ?? 'No description'),
                ],
              ),
            ),
            Icon(
                todo.completed
                    ? Icons.check_box
                    : Icons.check_box_outline_blank,
                size: iconSize),
          ]),
        ),
      ),
    );
  }
}

class AddTaskForm extends StatefulWidget {
  @override
  _AddTaskFormState createState() => _AddTaskFormState();
}

class _AddTaskFormState extends State<AddTaskForm> {
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();

  Future<void> _saveTask() async {

    // get the current text field contents
    String name = _nameController.text;
    String description = _descriptionController.text;

    // create a new Task from the form values
    // `isComplete` is also required, but should start false in a new Task
    Task newTask = Task(
        name: name,
        description: description.isNotEmpty ? description : null,
        completed: false);

    try {
      // to write data to DataStore, we simply pass an instance of a model to
      // Amplify.DataStore.save()
      await Amplify.DataStore.save(newTask);

      // after creating a new Task, close the form
      Navigator.of(context).pop();
    } catch (e) {
      print('An error occurred while saving Task: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Add Task'),
      ),
      body: Container(
        padding: EdgeInsets.all(8.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                  controller: _nameController,
                  decoration: InputDecoration(filled: true, labelText: 'Name')),
              TextFormField(
                  controller: _descriptionController,
                  decoration:
                  InputDecoration(filled: true, labelText: 'Description')),
              ElevatedButton(onPressed: _saveTask, child: Text('Save'))
            ],
          ),
        ),
      ),
    );
  }
}


/*import 'package:flutter/material.dart';
import 'package:time_manager/auth_page.dart';
import 'package:time_manager/task_explorer.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Task Manager',
      initialRoute: '/', // Start the app with the "/" named route // Warning: When using initialRoute, don’t define a home property.
      routes: {
        '/': (context) => const TaskExplorer(),
        '/auth': (context) => const AuthPage(), // TODO: https://docs.flutter.dev/cookbook/navigation/navigate-with-arguments
      },
    );
  }
}*/