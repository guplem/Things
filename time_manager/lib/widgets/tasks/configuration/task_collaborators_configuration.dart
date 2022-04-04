import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:time_manager/poy/utils/debug.dart';
import 'package:time_manager/poy/utils/flutter_shortcuts.dart';
import 'package:time_manager/theme/custom_theme.dart';
import 'package:time_manager/widgets/card_custom.dart';
import 'package:time_manager/widgets/section_title.dart';
import 'package:time_manager/widgets/section_title_padded.dart';

import '../../../models/ModelProvider.dart';

class TaskCollaboratorsConfiguration extends StatefulWidget {
  Set<String> collaborators;
  Function(Set<String> newCollaborators) onSave;

  TaskCollaboratorsConfiguration({Key? key, required this.collaborators, required this.onSave}) : super(key: key);

  @override
  State<TaskCollaboratorsConfiguration> createState() => _TaskCollaboratorsConfigurationState();
}

class _TaskCollaboratorsConfigurationState extends State<TaskCollaboratorsConfiguration> {
  final TextEditingController searchUserController = TextEditingController();
  late Set<String> collaborators;

  @override
  void initState() {
    collaborators = widget.collaborators;
    super.initState();
  }

  @override
  void dispose() {
    searchUserController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CardCustom(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle("Collaborators"),
          // TextField(
          //   onChanged: (text) {
          //     print('First text field: $text');
          //     log("LOG THIS");
          //   },
          // ),
          TextField(
            controller: searchUserController,
            decoration: const InputDecoration(
              // border: OutlineInputBorder(),
              hintText: 'Add a collaborator',
            ),
            onChanged: (text) async {
              setState(() {
                Debug.log("ON CHANGED");
              });
            },
            onEditingComplete: () {
              print("EDIT COMPLETED");
              FocusManager.instance.primaryFocus?.unfocus();
            },
          )
        ],
      ),
    );
  }

  addCollaborator(collaborator) {}

// Future<void> _saveTask() async {
//   try {
//     // to write data to DataStore, we simply pass an instance of a model to
//     // Amplify.DataStore.save()
//     Task newTask = widget.task.copyWith(priority: priority);
//     await Amplify.DataStore.save(newTask);
//     try {
//       widget.functionToCallOnceCompleted(newTask);
//     } catch (e) {
//       Debug.logError('An error occurred in the callback function: $e');
//     }
//   } catch (e) {
//     Debug.logError('An error occurred while saving Task: $e');
//   }
// }
}
