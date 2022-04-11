import 'package:flutter/material.dart';
import 'package:time_manager/models/ModelProvider.dart';
import 'package:time_manager/theme/custom_theme.dart';
import 'package:time_manager/widgets/buttons/elevated_button_custom.dart';
import 'package:time_manager/widgets/cards/card_custom.dart';
import 'package:time_manager/widgets/texts/section_title.dart';

class TaskMissingCollaboratorsRejection extends StatefulWidget {
  TaskMissingCollaboratorsRejection({Key? key, required this.onSave, required this.task}) : super(key: key);

  Task task;
  Function(List<UserData> missingUsers, List<UserData> presentUsers) onSave;

  @override
  State<TaskMissingCollaboratorsRejection> createState() => _TaskMissingCollaboratorsRejectionState();
}

class _TaskMissingCollaboratorsRejectionState extends State<TaskMissingCollaboratorsRejection> {
  List<UserData> presentUsers = [];
  List<UserData> missingUsers = [];

  @override
  Widget build(BuildContext context) {
    return CardCustom(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SectionTitle("Who are you missing?"),
          const SizedBox(height: CustomTheme.standardSeparation),
          ElevatedButtonCustom(
              child: const Text("Save"),
              onPressed: () {
                widget.onSave(missingUsers, presentUsers);
              }),
        ],
      ),
    );
  }
}
