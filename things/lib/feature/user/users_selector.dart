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
    required Set<UserFS> initialValue,
    required this.excludeFromSearch,
    required Function(Set<UserFS> newValue) onUpdate,
  }) : super(
          key: key,
          onUpdate: onUpdate,
          initialValue: initialValue,
        );

  @override
  State<UsersSelector> createState() => _UsersSelectorState();
}

class _UsersSelectorState extends State<UsersSelector> {
  final TextEditingController searchTextController = TextEditingController();
  late Set<UserFS>? selected;
  Set<UserFS> resultOfSearch = {};

  @override
  void initState() {
    super.initState();
    selected = widget.initialValue;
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
          ...selected ?? {},
          ...resultOfSearch.where((element) => !(selected ?? {}).contains(element)),
        ].map((user) => UserInListPreview(
              user: user,
              selected: (selected ?? {}).contains(user),
              canBeAltered: user.id! != LoggedUserProvider.instance.user.id,
              onButtonPressed: selected == null
                  ? null
                  : () => setState(() {
                        selected!.contains(user) ? selected!.remove(user) : selected!.add(user);
                        widget.onUpdate(selected);
                      }),
            )),
        if (selected == null)
          ...List.generate(widget.initialValue.length, (index) {
            return const ShimmerEffect(enabled: true, fill: true, child: Text("dummy"));
          }),
        TextField(
          controller: searchTextController,
          decoration: InputDecoration(
            // border: OutlineInputBorder(),
            hintText: localizedText(context).selectA(localizedText(context).user(1)),
          ),
          enabled: selected != null,
          onChanged: (newSearchText) async {
            // Debug.log("Search text changed. New text: '$newSearchText'");
            if (selected != null && newSearchText.isNotEmpty) {
              List<UserFS> users = await UserFS.usersSearchFuture(newSearchText);
              users.removeWhere((element) => selected!.contains(element));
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
      ],
    );
  }
}

// TODO: Move to separate file
class UserInListPreview extends StatelessWidget {
  final UserFS user;
  final bool selected;
  final Function? onButtonPressed;
  final bool canBeAltered;

  const UserInListPreview({required this.user, Key? key, required this.selected, required this.onButtonPressed, this.canBeAltered = true}) : super(key: key);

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
            onPressed: !canBeAltered || onButtonPressed == null ? null : () => onButtonPressed!(),
            icon: selected ? const Icon(Icons.check_box_rounded) : const Icon(Icons.check_box_outline_blank_rounded),
          ),
        ],
      ),
    );
  }
}
