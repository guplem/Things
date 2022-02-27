import 'package:flutter/material.dart';

class TaskExplorer extends StatelessWidget {
  const TaskExplorer({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: Center(child: TextButton(child: const Text("TASK EXPLORER"), onPressed: () => Navigator.pushNamed(context, '/auth') ),));
  }
}
