import 'package:amplify_api/amplify_api.dart';
import 'package:amplify_flutter/amplify_flutter.dart';
import 'package:flutter/material.dart';
import 'package:time_manager/poy/utils/debug.dart';
import 'package:time_manager/theme/custom_theme.dart';
import 'package:time_manager/utils.dart';
import 'package:time_manager/widgets/card_custom.dart';
import 'package:time_manager/widgets/outlined_button_custom.dart';
import 'package:time_manager/widgets/section_title.dart';

import '../../../models/ModelProvider.dart';

class TaskCollaboratorsConfiguration extends StatefulWidget {
  Set<UserData> collaborators;
  Function(Set<UserData> newCollaborators) onSave;

  TaskCollaboratorsConfiguration({Key? key, required this.collaborators, required this.onSave}) : super(key: key);

  @override
  State<TaskCollaboratorsConfiguration> createState() => _TaskCollaboratorsConfigurationState();
}

class _TaskCollaboratorsConfigurationState extends State<TaskCollaboratorsConfiguration> {
  final TextEditingController searchUserController = TextEditingController();
  late Set<UserData> collaborators;
  Set<UserData> searchedUsers = {};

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
    Debug.log("Building collaborators configuration. ${collaborators.length} collaborators. ${searchedUsers.length} searched.");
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
            onChanged: (newSearchText) async {
              Debug.log("Search text changed. New text: '$newSearchText'");

              if (newSearchText.isNotEmpty) {
                try {
                  List<UserData> users =
                      await Amplify.DataStore.query(UserData.classType, where: UserData.USERNAME.beginsWith(newSearchText).and(UserData.USER.ne(Utils.userId)));
                  print('Query result: ' + users.toString());

                  setState(() {
                    users.removeWhere((element) => collaborators.contains(element));
                    searchedUsers = users.toSet();
                  });
                } on ApiException catch (e) {
                  print('Query failed: $e');
                }
              } else {
                setState(() {
                  searchedUsers = {};
                });
              }
            },
            onEditingComplete: () {
              FocusManager.instance.primaryFocus?.unfocus();
            },
          ),
          if (searchedUsers.isNotEmpty)
            ...searchedUsers
                .map((e) => UserInCollaboratorsList(
                      user: e,
                      isACollaborator: false,
                      onButtonPressed: () {
                        setState(() {
                          collaborators.add(e);
                          searchUserController.clear();
                          searchedUsers = {};
                          widget.onSave(collaborators);
                        });
                      },
                    ))
                .toList(),
          ...collaborators
              .map((e) => UserInCollaboratorsList(
                    user: e,
                    isACollaborator: true,
                    onButtonPressed: () {
                      setState(() {
                        collaborators.remove(e);
                        widget.onSave(collaborators);
                      });
                    },
                  ))
              .toList(),
        ],
      ),
    );
  }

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
  bool isACollaborator;
  Function onButtonPressed;
  bool hideButton;

  UserInCollaboratorsList({required this.user, Key? key, required this.isACollaborator, required this.onButtonPressed, this.hideButton = false}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
          left: CustomTheme.standardHorizontalPadding.left, right: CustomTheme.standardHorizontalPadding.right * 0.2, top: CustomTheme.standardSeparation * 0.5),
      child: Row(
        children: [
          Text(user.username ?? "No username"),
          const Spacer(),
          if (isACollaborator && !hideButton) IconButton(onPressed: () => onButtonPressed(), icon: const Icon(Icons.close)),
          if (!isACollaborator && !hideButton) OutlinedButtonCustom(onPressed: () => onButtonPressed(), child: const Text("Add")),
        ],
      ),
    );
  }
}
