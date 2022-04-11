import 'package:amplify_api/amplify_api.dart';
import 'package:amplify_flutter/amplify_flutter.dart';
import 'package:flutter/material.dart';
import 'package:time_manager/poy/utils/debug.dart';
import 'package:time_manager/theme/custom_theme.dart';
import 'package:time_manager/utils.dart';
import 'package:time_manager/widgets/cards/card_custom.dart';
import 'package:time_manager/widgets/buttons/outlined_button_custom.dart';
import 'package:time_manager/widgets/texts/section_title.dart';

import 'package:time_manager/models/ModelProvider.dart';

class TaskParticipantsConfiguration extends StatefulWidget {
  Set<TaskParticipation> taskParticipants;
  Function(Set<UserData> newParticipants) onSave;

  TaskParticipantsConfiguration({Key? key, required this.taskParticipants, required this.onSave}) : super(key: key);

  @override
  State<TaskParticipantsConfiguration> createState() => _TaskParticipantsConfigurationState();
}

class _TaskParticipantsConfigurationState extends State<TaskParticipantsConfiguration> {
  final TextEditingController searchUserController = TextEditingController();
  late Set<UserData> userParticipants = {};
  Set<UserData> searchedUsers = {};

  @override
  void initState() {
    Debug.log("AT START OF INIT STATE ${widget.taskParticipants.length} taskParticipants have been found");
    _getUserParticipants();
    super.initState();
  }

  @override
  void dispose() {
    searchUserController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Debug.log(
        "Building participants configuration. ${widget.taskParticipants.length} participants in the task, ${userParticipants.length} loaded users. ${searchedUsers.length} searched.");
    return CardCustom(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle("Participants"),
          if (searchedUsers.isNotEmpty)
            ...searchedUsers
                .map((e) => UserInCollaboratorsList(
                      user: e,
                      isACollaborator: false,
                      onButtonPressed: () {
                        setState(() {
                          userParticipants.add(e);
                          searchUserController.clear();
                          searchedUsers = {};
                          widget.onSave(userParticipants);
                        });
                      },
                    ))
                .toList(),
          TextField(
            controller: searchUserController,
            decoration: const InputDecoration(
              // border: OutlineInputBorder(),
              hintText: 'Add a participant',
            ),
            onChanged: (newSearchText) async {
              Debug.log("Search text changed. New text: '$newSearchText'");
              if (newSearchText.isNotEmpty) {
                try {
                  List<UserData> users = await Amplify.DataStore.query(UserData.classType,
                      where: (UserData.USERNAME.beginsWith(newSearchText).or(UserData.USERNAME.contains(newSearchText))).and(UserData.USER.ne(Utils.user)));
                  // TODO: Limit the results (max 5?)

                  setState(() {
                    users.removeWhere((element) => userParticipants.contains(element));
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
          ...userParticipants
              .map((e) => UserInCollaboratorsList(
                    user: e,
                    hideButton: Utils.user == e.user,
                    isACollaborator: true,
                    onButtonPressed: () {
                      setState(() {
                        userParticipants.remove(e);
                        widget.onSave(userParticipants);
                      });
                    },
                  ))
              .toList(),
        ],
      ),
    );
  }

  void _getUserParticipants() async {
    Set<UserData> users = {};

    for (var participant in widget.taskParticipants) {
      Debug.log("Looking for user with id: " + participant.user);
      List<UserData> usersFound = await Amplify.DataStore.query(UserData.classType, where: UserData.USER.eq(participant.user));
      Debug.log("Found users: " + usersFound.length.toString());
      if (usersFound.isNotEmpty) {
        users.add(usersFound.first);
      }
    }

    Debug.log("FOUND ${users.length} CONSTRUCTING TASK_PARTICIPANTS_CONFIGURATION");
    setState(() {
      userParticipants.addAll(users);
    });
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
          left: CustomTheme.standardHorizontalPadding.left, right: CustomTheme.standardHorizontalPadding.right * 0.2, top: !hideButton? CustomTheme.standardSeparation * 0.5 : CustomTheme.standardSeparation * 1.5, bottom: !hideButton? 0 : 10),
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
