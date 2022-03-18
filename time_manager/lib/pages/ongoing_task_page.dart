import 'package:amplify_flutter/amplify_flutter.dart';
import 'package:flutter/material.dart';
import 'package:time_manager/pages/task_explorer_page.dart';
import 'package:time_manager/poy/debug.dart';
import 'package:time_manager/poy/flutter_shortcuts.dart';
import 'package:time_manager/poy/string_extensions.dart';
import 'package:time_manager/utils.dart';
import 'package:time_manager/widgets/card_custom.dart';

import '../models/ModelProvider.dart';

class OngoingTaskPage extends StatelessWidget {
  Task task;

  OngoingTaskPage({Key? key, required this.task}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15.0, vertical: 50),
          child: CardCustom(
            child: Padding(
              padding: const EdgeInsets.all(15.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 30),
                  Text(
                    task.name.capitalize(),
                    style: Theme.of(context).textTheme.headline4,
                  ),
                  const SizedBox(height: 5),
                  Text(
                    task.description ?? "",
                    style: Theme.of(context).textTheme.subtitle1,
                  ),
                  const Spacer(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      TextButton(
                        onPressed: () async {
                          List<UserData> userData = await Amplify.DataStore.query(UserData.classType, where: UserData.USER.eq(Utils.userId));
                          Amplify.DataStore.save(userData.first.copyWith(selectedTaskOngoing: false));
                          FlutterShortcuts.pushAndRemoveAllPrevious(context, TaskExplorerPage());
                        },
                        child: Text("Cancel"),
                      ),
                      ElevatedButton(
                        onPressed: () async {
                          Amplify.DataStore.save(task.copyWith(completed: true));
                          // Amplify.DataStore.save(userData!.copyWith(selectedTaskId: "", selectedTaskOngoing: false));
                          List<UserData> userData = await Amplify.DataStore.query(UserData.classType, where: UserData.USER.eq(Utils.userId));
                          Amplify.DataStore.save(userData.first.copyWith(selectedTaskId: "", selectedTaskOngoing: false));
                          FlutterShortcuts.pushAndRemoveAllPrevious(context, TaskExplorerPage());
                        },
                        child: Text("Finish"),
                      ),
                    ],
                  )
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
