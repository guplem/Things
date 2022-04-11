import 'package:amplify_flutter/amplify_flutter.dart';
import 'package:flutter/material.dart';
import 'package:time_manager/models/ModelProvider.dart';
import 'package:time_manager/pages/task_details_page.dart';
import 'package:time_manager/pages/task_rejection_page.dart';
import 'package:time_manager/poy/extensions/string_extensions.dart';
import 'package:time_manager/poy/utils/flutter_shortcuts.dart';
import 'package:time_manager/theme/custom_theme.dart';
import 'package:time_manager/utils.dart';
import 'package:time_manager/widgets/buttons/elevated_button_custom.dart';
import 'package:time_manager/widgets/texts/description_text.dart';
import 'package:time_manager/widgets/texts/small_title.dart';

class TaskFeatured extends StatelessWidget {
  Task task;

  TaskFeatured({Key? key, required this.task}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Builder(builder: (context) {
      return GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () async {
          UserData loggedUserData = await Utils.getUserData();
          List<TaskParticipation> participations = await Amplify.DataStore.query(TaskParticipation.classType, where: TaskParticipation.TASK.eq(task.id));
          FlutterShortcuts.pushPage(
              context,
              TaskDetailsPage(
                task: task,
                loggedUserData: loggedUserData,
                participants: participations.toSet(),
              ));
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: IconButton(
                padding: EdgeInsets.zero, // To remove the default padding
                constraints: const BoxConstraints(), // To remove the default padding
                icon: const Icon(Icons.close),
                onPressed: () async {
                  UserData loggedUserData = await Utils.getUserData();
                  FlutterShortcuts.pushPage(
                    context,
                    TaskRejectionPage(
                      task: task,
                      userData: loggedUserData,
                    ));
                },
              ),
            ),
            const SizedBox(height: CustomTheme.standardSeparation / 3),
            SmallTitle(task.name.capitalize()),
            const SizedBox(height: CustomTheme.standardSeparation / 3),
            DescriptionText(task.description != null ? task.description! : ""),
            const Spacer(),
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButtonCustom(
                onPressed: () async {
                  List<UserData> userData = await Amplify.DataStore.query(UserData.classType, where: UserData.USER.eq(Utils.user));
                  Amplify.DataStore.save(userData.first.copyWith(selectedTaskOngoing: true));
                },
                child: const Text("Start"),
              ),
            )
          ],
        ),
      );
    });
  }
}
