import 'package:flutter/material.dart';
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
}