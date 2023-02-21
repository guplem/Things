import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:things/feature/user/model/user_fs.dart';
import 'package:things/feature/user/logged_user_provider.dart';
import 'package:things/theme/custom_theme.dart';
import 'package:things/widgets/gap.dart';
import 'package:things/widgets/title_of_card.dart';

class UsersSelector extends StatefulWidget {
  const UsersSelector({Key? key, required this.onSave,  this.excludedFromSearch = const [], required this.alreadySelectedUsers}) : super(key: key);

  final List<UserFS> alreadySelectedUsers;
  final Function(List<UserFS> finalSelectedUsers) onSave;
  final List<String> excludedFromSearch;

  @override
  State<UsersSelector> createState() => _UsersSelectorState();
}

class _UsersSelectorState extends State<UsersSelector> {
  final TextEditingController searchUserController = TextEditingController();
  Set<UserFS> resultOfSearch = {};

  List<UserFS> initialSelectedUsers = [];
  List<UserFS> finalSelectedUsers = [];

  @override
  void initState() {
    initialSelectedUsers = widget.alreadySelectedUsers;
    finalSelectedUsers = widget.alreadySelectedUsers;
    super.initState();
  }

  @override
  void dispose() {
    searchUserController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Theme.of(context).colorScheme.secondaryContainer,
      child: Padding(
        padding: CustomTheme.paddingInnerCard,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const TitleOfCard(title: "Who are you missing?"),
            const Gap.verticalNewSection(),
            ...initialSelectedUsers.map((user) => UserInList(
                  user: user,
                  isMissing: finalSelectedUsers.contains(user),
                  onButtonPressed: () => setState(() => finalSelectedUsers.contains(user) ? finalSelectedUsers.remove(user) : finalSelectedUsers.add(user)),
                )),
            ...finalSelectedUsers.where((element) => !initialSelectedUsers.contains(element) && !resultOfSearch.contains(element)).map((user) => UserInList(
                  user: user,
                  isMissing: finalSelectedUsers.contains(user),
                  onButtonPressed: () => setState(() => finalSelectedUsers.contains(user) ? finalSelectedUsers.remove(user) : finalSelectedUsers.add(user)),
                )),
            ...resultOfSearch.where((element) => !finalSelectedUsers.contains(element)).map((user) => UserInList(
                  user: user,
                  isMissing: finalSelectedUsers.contains(user),
                  onButtonPressed: () => setState(() => finalSelectedUsers.contains(user) ? finalSelectedUsers.remove(user) : finalSelectedUsers.add(user)),
                )),
            TextField(
              controller: searchUserController,
              decoration: const InputDecoration(
                // border: OutlineInputBorder(),
                hintText: 'Select a user',
              ),
              onChanged: (newSearchText) async {
                // Debug.log("Search text changed. New text: '$newSearchText'");
                if (newSearchText.isNotEmpty) {
                  List<UserFS> users = await UserFS.usersSearchFuture(newSearchText);
                  users.removeWhere((element) => finalSelectedUsers.contains(element));
                  setState(() {
                    resultOfSearch = users.where((element) => !widget.excludedFromSearch.contains(element.id)).toSet();
                  });
                } else {
                  setState(() {
                    resultOfSearch = {};
                  });
                }
              },
              onEditingComplete: () {
                FocusManager.instance.primaryFocus?.unfocus();
              },
            ),
            const Gap.verticalNewSection(),
            ElevatedButton(
                child: const Text("Save"),
                onPressed: () {
                  widget.onSave(finalSelectedUsers);
                }),
          ],
        ),
      ),
    );
  }
}

class UserInList extends StatelessWidget {
  final UserFS user;
  final bool isMissing;
  final Function onButtonPressed;

  const UserInList({required this.user, Key? key, required this.isMissing, required this.onButtonPressed}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: CustomTheme.spaceHorizontal, right: CustomTheme.spaceHorizontal * 0.2, top: CustomTheme.spaceVertical, bottom: 0),
      child: Row(
        children: [
          //TODO: Add user profile image leading it. Also, Instead of row with padding this could be a ListTile (with leading, trail, padding, ...)
          Text(user.displayName ?? "No username"),
          const Spacer(),
          IconButton(
              onPressed: user.id! == Provider.of<LoggedUserProvider>(context, listen: false).user.id ? null : () => onButtonPressed(),
              icon: isMissing ? const Icon(Icons.check_box_rounded) : const Icon(Icons.check_box_outline_blank_rounded)),
        ],
      ),
    );
  }
}
