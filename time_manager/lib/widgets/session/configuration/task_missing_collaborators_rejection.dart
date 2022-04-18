import 'package:amplify_api/amplify_api.dart';
import 'package:amplify_flutter/amplify_flutter.dart';
import 'package:flutter/material.dart';
import 'package:time_manager/models/ModelProvider.dart';
import 'package:time_manager/poy/utils/debug.dart';
import 'package:time_manager/theme/custom_theme.dart';
import 'package:time_manager/utils.dart';
import 'package:time_manager/widgets/buttons/elevated_button_custom.dart';
import 'package:time_manager/widgets/cards/card_custom.dart';
import 'package:time_manager/widgets/texts/section_title.dart';

class TaskMissingCollaboratorsRejection extends StatefulWidget {
  TaskMissingCollaboratorsRejection({Key? key, required this.onSave, required this.task}) : super(key: key);

  Task task;
  Function(List<UserData> missingUsers) onSave;

  @override
  State<TaskMissingCollaboratorsRejection> createState() => _TaskMissingCollaboratorsRejectionState();
}

class _TaskMissingCollaboratorsRejectionState extends State<TaskMissingCollaboratorsRejection> {
  final TextEditingController searchUserController = TextEditingController();
  Set<UserData> searchedUsers = {};

  List<UserData> participants = [];
  List<UserData> missingUsers = [];

  @override
  void initState() {
    Amplify.DataStore.query(TaskParticipation.classType, where: TaskParticipation.TASK.eq(widget.task.id)).then((taskParticipations) async {
      for (TaskParticipation participation in taskParticipations) {
        // TODO: Search if it is possible to query them with one call instead of doing one call per participation
        Amplify.DataStore.query(UserData.classType, where: UserData.USER.eq(participation.user)).then((userData) {
          if (userData.isNotEmpty) {
            setState(() {
              participants.add(userData.first);
            });
          }
        });
      }
    });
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
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const SectionTitle("Who are you missing?"),
          const SizedBox(height: CustomTheme.standardSeparation),
          ...participants.map((user) => UserInList(
                user: user,
                isMissing: missingUsers.contains(user),
                onButtonPressed: () => setState(() => missingUsers.contains(user) ? missingUsers.remove(user) : missingUsers.add(user)),
              )),
          ...missingUsers.where((element) => !participants.contains(element) && !searchedUsers.contains(element)).map((user) => UserInList(
                user: user,
                isMissing: missingUsers.contains(user),
                onButtonPressed: () => setState(() => missingUsers.contains(user) ? missingUsers.remove(user) : missingUsers.add(user)),
              )),
          ...searchedUsers.map((user) => UserInList(
                user: user,
                isMissing: missingUsers.contains(user),
                onButtonPressed: () => setState(() => missingUsers.contains(user) ? missingUsers.remove(user) : missingUsers.add(user)),
              )),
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
                    users.removeWhere((element) => participants.contains(element));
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
          const SizedBox(height: CustomTheme.standardSeparation),
          ElevatedButtonCustom(
              child: const Text("Save"),
              onPressed: () {
                widget.onSave(missingUsers);
              }),
        ],
      ),
    );
  }
}

class UserInList extends StatelessWidget {
  UserData user;
  bool isMissing;
  Function onButtonPressed;

  UserInList({required this.user, Key? key, required this.isMissing, required this.onButtonPressed}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
          left: CustomTheme.standardHorizontalPadding.left,
          right: CustomTheme.standardHorizontalPadding.right * 0.2,
          top: CustomTheme.standardSeparation * 0.5,
          bottom: 0),
      child: Row(
        children: [
          Text(user.username ?? "No username"),
          const Spacer(),
          IconButton(onPressed: () => onButtonPressed(), icon: isMissing ? const Icon(Icons.check_box_rounded) : const Icon(Icons.check_box_outline_blank_rounded)),
        ],
      ),
    );
  }
}
