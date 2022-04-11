import 'package:amplify_flutter/amplify_flutter.dart';
import 'package:flutter/material.dart';
import 'package:time_manager/pages/task_details_page.dart';
import 'package:time_manager/poy/extensions/string_extensions.dart';
import 'package:time_manager/poy/utils/debug.dart';
import 'package:time_manager/poy/utils/flutter_shortcuts.dart';
import 'package:time_manager/theme/custom_theme.dart';
import 'package:time_manager/utils.dart';
import 'package:time_manager/widgets/cards/card_custom.dart';
import 'package:time_manager/widgets/texts/description_text.dart';
import 'package:time_manager/widgets/texts/small_title.dart';

import 'package:time_manager/models/ModelProvider.dart';

class TaskCard extends StatelessWidget {
  final double iconSize = 24.0;
  final Task task;

  TaskCard({required this.task});

  void _deleteTask(BuildContext context) async {
    try {
      // to delete data from DataStore, we pass the model instance to
      // Amplify.DataStore.delete()
      await Amplify.DataStore.delete(task);
    } catch (e) {
      print('An error occurred while deleting Task: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return CardCustom(
      child: InkWell(
        onTap: () async {
          UserData loggedUserData = await Utils.getUserData();
          List<TaskParticipation> participations = await Amplify.DataStore.query(TaskParticipation.classType, where: TaskParticipation.TASK.eq(task.id));
          Debug.log("BEFORE OPENING DETAILS, ${participations.length} participations have been found");
          FlutterShortcuts.pushPage(context, TaskDetailsPage(task: task, loggedUserData: loggedUserData, participants: participations.toSet()));
        },
        onLongPress: () {
          FlutterShortcuts.showAlertDialog(context, 'Do you want to delete the task "${task.name}"?', actions: {"Cancel": null, "Ok": () => _deleteTask(context)});
        },
        child: Row(children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SmallTitle(task.name.capitalize()),
                const SizedBox(height: CustomTheme.standardSeparation / 3),
                DescriptionText(task.description ?? ''),
              ],
            ),
          ),
          const SizedBox(width: CustomTheme.standardSeparation / 3),
          GestureDetector(
              child: Icon(task.completed ? Icons.check_box : Icons.check_box_outline_blank, size: iconSize),
              onTap: () async {
                await Amplify.DataStore.save(task.copyWith(completed: !task.completed));
              }),
        ]),
      ),
    );
  }
}
