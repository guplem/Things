import 'package:flutter/material.dart';
import 'package:time_manager/poy/utils/debug.dart';
import 'package:time_manager/theme/custom_theme.dart';
import 'package:time_manager/widgets/card_custom.dart';
import 'package:time_manager/widgets/section_title.dart';

import '../../../models/ModelProvider.dart';

class TaskCollaboratorsConfiguration extends StatefulWidget {
  Set<TaskUserData> collaborators;
  Function(Set<String> newCollaborators) onSave;

  TaskCollaboratorsConfiguration({Key? key, required this.collaborators, required this.onSave}) : super(key: key);

  @override
  State<TaskCollaboratorsConfiguration> createState() => _TaskCollaboratorsConfigurationState();
}

class _TaskCollaboratorsConfigurationState extends State<TaskCollaboratorsConfiguration> {
  final TextEditingController searchUserController = TextEditingController();
  late Set<TaskUserData> collaborators;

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
    Debug.log("Building collaborators configuration. ${collaborators.length} coll.");
    return CardCustom(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle("Collaborators"),
          TextField(
            controller: searchUserController,
            decoration: const InputDecoration(
              // border: OutlineInputBorder(),
              hintText: 'Add a collaborator',
            ),
            onChanged: (text) async {
              setState(() {
                Debug.log("Search text changed. New text: '$text'");
              });
            },
            onEditingComplete: () {
              FocusManager.instance.primaryFocus?.unfocus();
            },
          ),
          ...collaborators.map((e) => UserInCollaboratorsList(user: e.userData,)).toList(),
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


class UserInCollaboratorsList extends StatelessWidget {
  UserData user;

  UserInCollaboratorsList({required this.user, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: CustomTheme.standardHorizontalPadding.left, right: CustomTheme.standardHorizontalPadding.right * 0.2, top: CustomTheme.standardSeparation * 0.5),
      child: Row(
        children: [
          Text(user.username ?? "No username"),
          const Spacer(),
          IconButton(onPressed: () => {}, icon: const Icon(Icons.close)),
        ],
      ),
    );
  }
}