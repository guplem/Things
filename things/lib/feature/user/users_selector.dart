import "package:flutter/material.dart";
import "package:things/custom_widgets/data_widget.dart";
import "package:things/feature/auth/logged_user_provider.dart";
import "package:things/feature/user/data/user_repository.dart";
import "package:things/feature/user/data/user_fs.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/flutter_essentials/library.dart";

class UsersSelector extends DataWidget {
  final Set<String> excludeFromResults;

  const UsersSelector({
    Key? key,
    required Set<UserFS> initialValue,
    required this.excludeFromResults,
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
        ].map((user) => CheckboxListTile(
              value: selected?.contains(user) ?? false,
              selected: selected?.contains(user) ?? false,
              title: Text(user.displayName ?? localizedText(context).noSomethingExist(localizedText(context).name)),
              enabled: user.id! != LoggedUserProvider.instance.user.id,
              onChanged: selected == null
                  ? null
                  : (state) => setState(() {
                        (state ?? false) ? selected!.add(user) : selected!.remove(user);
                        widget.onUpdate(selected);
                      }),
            )),
        ShimmerEffect.lines(enabled: selected == null, lines: widget.initialValue.length),
        TextField(
          controller: searchTextController,
          decoration: InputDecoration(
            // border: OutlineInputBorder(),
            hintText: localizedText(context).selectAMasc(localizedText(context).user(1)),
          ),
          enabled: selected != null,
          onChanged: (newSearchText) async {
            // Debug.log("Search text changed. New text: '$newSearchText'");
            if (selected != null && newSearchText.isNotEmpty) {
              Set<UserFS> users = await UserRepository().usersSearchFuture(newSearchText);
              users.removeWhere((element) => selected!.contains(element));
              setState(() {
                resultOfSearch = users.where((element) => !widget.excludeFromResults.contains(element.id)).toSet();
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
