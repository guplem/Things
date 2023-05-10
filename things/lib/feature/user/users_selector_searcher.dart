import "package:flutter/material.dart";
import "package:things/data_widget.dart";
import "package:things/feature/auth/logged_user_provider.dart";
import "package:things/feature/user/model/user_fs.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/theme/theme.dart";

class UsersSelector extends DataWidget {
  final Set<String> excludeFromSearch;

  const UsersSelector({
    Key? key,
    required Set<UserFS>? initialValue,
    required this.excludeFromSearch,
    required Function(Set<UserFS> newValue) onUpdate,
  }) : super(
          key: key,
          onUpdate: onUpdate,
          initialValue: initialValue,
        );

  @override
  State<UsersSelector> createState() => _MembersSearcherState();
}

class _MembersSearcherState extends State<UsersSelector> {
  final TextEditingController searchTextController = TextEditingController();
  late Set<UserFS> selectedUsers;
  Set<UserFS> resultOfSearch = {};

  @override
  void initState() {
    super.initState();
    selectedUsers = widget.initialValue ?? /* Placeholder */ {};
  }

  @override
  void dispose() {
    searchTextController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Gap.verticalNewSection(),
        ...[
          ...selectedUsers,
          ...resultOfSearch.where((element) => !selectedUsers.contains(element)),
        ].map((user) => UserInList(
              user: user,
              selected: selectedUsers.contains(user),
              onButtonPressed: () => setState(() {
                selectedUsers.contains(user) ? selectedUsers.remove(user) : selectedUsers.add(user);
                widget.onUpdate(selectedUsers);
              }),
            )),
        TextField(
          controller: searchTextController,
          decoration: InputDecoration(
            // border: OutlineInputBorder(),
            hintText: localizedText(context).selectA(localizedText(context).user(1)),
          ),
          onChanged: (newSearchText) async {
            // Debug.log("Search text changed. New text: '$newSearchText'");
            if (newSearchText.isNotEmpty) {
              List<UserFS> users = await UserFS.usersSearchFuture(newSearchText);
              users.removeWhere((element) => selectedUsers.contains(element));
              setState(() {
                resultOfSearch = users.where((element) => !widget.excludeFromSearch.contains(element.id)).toSet();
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
        // const Gap.verticalNewSection(),
        // FilledButton(
        //     child: Text(localizedText(context).save),
        //     onPressed: () {
        //       widget.onUpdate(selectedUsers);
        //     }),
      ],
    );
  }
}
/////////

class UserInList extends StatelessWidget {
  final UserFS user;
  final bool selected;
  final Function onButtonPressed;

  const UserInList({required this.user, Key? key, required this.selected, required this.onButtonPressed}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: ThemeCustom.spaceHorizontal, right: ThemeCustom.spaceHorizontal * 0.2, top: ThemeCustom.spaceVertical, bottom: 0),
      child: Row(
        children: [
          //TODO: Add user profile image leading it. Also, Instead of row with padding this could be a ListTile (with leading, trail, padding, ...)
          Text(user.displayName ?? "${localizedText(context).no} ${localizedText(context).user(1).toLowerCase()} ${localizedText(context).name.toLowerCase()}"),
          const Spacer(),
          IconButton(
              onPressed: user.id! == LoggedUserProvider.instance.user.id ? null : () => onButtonPressed(),
              icon: selected ? const Icon(Icons.check_box_rounded) : const Icon(Icons.check_box_outline_blank_rounded)),
        ],
      ),
    );
  }
}
