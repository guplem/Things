import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:things/models/group_fs.dart';
import 'package:things/models/logged_user_provider.dart';
import 'package:things/models/user_fs.dart';
import 'package:things/pages/group_details_page.dart';
import 'package:things/poy/utils/flutter_shortcuts.dart';
import 'package:things/theme/custom_theme.dart';
import 'package:things/poy/extensions/string_extensions.dart';

class GroupCard extends StatefulWidget {
  GroupCard({required this.group, required this.user, Key? key}) : super(key: key);

  GroupFS group;
  UserFS user;

  @override
  State<GroupCard> createState() => _GroupCardState();
}

class _GroupCardState extends State<GroupCard> {
  // late String? _selectedGroup;

  // void initState() {
  //   _selectedGroup = widget.user.selectedGroup;
  //   super.initState();
  // }

  @override
  Widget build(BuildContext context) {
    print("Building group card of group ${widget.group.name} (${widget.group.id})");

    return Card(
      elevation: 0,
      // https://api.flutter.dev/flutter/material/Card-class.html#:~:text=elevated%2C%20filled%20and%20outlined%20types%2C%20as%20described%20in%3A%20https%3A//m3.material.io/components/cards/overview
      color: Theme.of(context).colorScheme.surfaceVariant,
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.all(CustomTheme.paddingBetweenCards / 2),
      // Because it will have the margin of the next card next to it
      child: ListTile(
        contentPadding: CustomTheme.cardInnerPadding,
        title: widget.group.name != null ? Text(widget.group.name!) : null,
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!widget.group.description.isNullOrEmpty) Text(widget.group.description!),
            getUsersWidget(),
          ],
        ),
        onTap: () => FlutterShortcuts.pushPage(context, GroupDetailsPage(user: Provider.of<LoggedUserProvider>(context, listen: false).user, groupOriginal: widget.group)),
        trailing: Radio<String>(
          value: widget.group.id!,
          groupValue: Provider.of<LoggedUserProvider>(context).user.selectedGroup,
          onChanged: (String? value) {
            UserFS.saveLoggedUser(Provider.of<LoggedUserProvider>(context, listen: false).user.copyWith(selectedGroup: widget.group.id)).then((value) {});
          },
        ),
      ),
    );
  }

  getUsersWidget() {
    return FutureBuilder<List<UserFS>>(
      future: UserFS.getUsersInGroup(widget.group),
      builder: ((BuildContext context, AsyncSnapshot<List<UserFS>> snapshot) {
        if (snapshot.hasData) {
          return Text(snapshot.data!.map((e) => e.id).join(", "));
        }
        if (snapshot.hasError) {
          Text("ERROR:" + snapshot.error.toString());
        }
        if (ConnectionState.waiting == snapshot.connectionState) {
          const Text("Loading...");
        }
        return Text(snapshot.connectionState.toString());
      }),
    );
  }
}
