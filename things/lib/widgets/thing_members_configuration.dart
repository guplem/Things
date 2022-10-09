import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:things/models/user_fs.dart';
import 'package:things/poy/utils/debug.dart';
import 'package:things/theme/custom_theme.dart';
import 'package:things/widgets/title_of_card.dart';

class TaskParticipantsConfiguration extends StatefulWidget {
  Set<UserFS> members;
  Function(Set<UserFS> newParticipants) onSave;

  TaskParticipantsConfiguration({Key? key, required this.members, required this.onSave}) : super(key: key);

  @override
  State<TaskParticipantsConfiguration> createState() => _TaskParticipantsConfigurationState();
}

class _TaskParticipantsConfigurationState extends State<TaskParticipantsConfiguration> {
  final TextEditingController searchUserController = TextEditingController();
  late Set<UserFS> userParticipants = {};
  Set<UserFS> searchedUsers = {};

  @override
  void initState() {
    Debug.log("AT START OF INIT STATE ${widget.members.length} taskParticipants have been found");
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
        "Building participants configuration. ${widget.members.length} participants in the task, ${userParticipants.length} loaded users. ${searchedUsers.length} searched.");
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const TitleOfCard(title: "Members"),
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

                  List<UserFS> users = await UserFS.searchUsersWith(newSearchText); // TODO: Limit the results (max 5?)
                  setState(() {
                    users.removeWhere((element) => userParticipants.contains(element));
                    searchedUsers = users.toSet();
                  });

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
              .map((user) => UserInCollaboratorsList(
            user: user,
            hideButton: Provider.of<UserFS>(context).id == user.id,
            isACollaborator: true,
            onButtonPressed: () {
              setState(() {
                userParticipants.remove(user);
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
    List<UserFS> users = await UserFS.getUsers(userParticipants.where((element) => element.id!=null).map((e) => e.id!).toList());

    Debug.log("FOUND ${users.length} CONSTRUCTING TASK_PARTICIPANTS_CONFIGURATION");
    setState(() {
      userParticipants.addAll(users);
    });
  }
}

class UserInCollaboratorsList extends StatelessWidget {
  UserFS user;
  bool isACollaborator;
  Function onButtonPressed;
  bool hideButton;

  UserInCollaboratorsList({required this.user, Key? key, required this.isACollaborator, required this.onButtonPressed, this.hideButton = false}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
          left: CustomTheme.standardHorizontalPadding.left, right: CustomTheme.standardHorizontalPadding.right * 0.2, top: !hideButton? CustomTheme.spaceBetweenCards * 2 : CustomTheme.spaceBetweenCards * 2, bottom: !hideButton? 0 : 10),
      child: Row(
        children: [
          Text(user.displayName ?? "No username"),
          const Spacer(),
          if (isACollaborator && !hideButton) IconButton(onPressed: () => onButtonPressed(), icon: const Icon(Icons.close)),
          if (!isACollaborator && !hideButton) OutlinedButton(onPressed: () => onButtonPressed(), child: const Text("Add")),
        ],
      ),
    );
  }
}
