import 'package:amplify_flutter/amplify_flutter.dart';
import 'package:flutter/material.dart';
import 'package:time_manager/poy/utils/flutter_shortcuts.dart';
import 'package:time_manager/poy/extensions/string_extensions.dart';
import 'package:time_manager/theme/custom_theme.dart';
import 'package:time_manager/utils.dart';
import 'package:time_manager/widgets/big_title.dart';
import 'package:time_manager/widgets/card_custom.dart';
import 'package:time_manager/widgets/elevated_button_custom.dart';

import '../../models/ModelProvider.dart';

class TaskOngoing extends StatelessWidget {
  const TaskOngoing({
    Key? key,
    required this.task,
  }) : super(key: key);

  final Task task;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: CustomTheme.standardSeparation * 2),
        BigTitle(task.name.capitalize()),
        const SizedBox(height: CustomTheme.standardSeparation / 3),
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
              },
              child: const Text("Stop"),
            ),
            ElevatedButtonCustom(
              onPressed: () async {
                Amplify.DataStore.save(task.copyWith(completed: true));
                // Amplify.DataStore.save(userData!.copyWith(selectedTaskId: "", selectedTaskOngoing: false));
                List<UserData> userData = await Amplify.DataStore.query(UserData.classType, where: UserData.USER.eq(Utils.userId));
                Amplify.DataStore.save(userData.first.copyWith(selectedTaskId: "", selectedTaskOngoing: false));
              },
              child: const Text("Finish"),
            ),
          ],
        )
      ],
    );
  }
}
