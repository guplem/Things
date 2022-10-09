import 'dart:math';

import 'package:flutter/material.dart';
import 'package:image_stack/image_stack.dart';
import 'package:provider/provider.dart';
import 'package:things/models/group_fs.dart';
import 'package:things/providers/logged_user_provider.dart';
import 'package:things/models/user_fs.dart';
import 'package:things/pages/group_details_page.dart';
import 'package:things/poy/utils/flutter_shortcuts.dart';
import 'package:things/theme/custom_theme.dart';
import 'package:things/poy/extensions/string_extensions.dart';

class GroupCard extends StatefulWidget {
  GroupCard({required this.group, Key? key}) : super(key: key);

  GroupFS group;

  @override
  State<GroupCard> createState() => _GroupCardState();
}

class _GroupCardState extends State<GroupCard> {
  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      // https://api.flutter.dev/flutter/material/Card-class.html#:~:text=elevated%2C%20filled%20and%20outlined%20types%2C%20as%20described%20in%3A%20https%3A//m3.material.io/components/cards/overview
      color: Theme.of(context).colorScheme.surfaceVariant,
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.all(CustomTheme.paddingBetweenCards / 2),
      // Because it will have the margin of the next card next to it
      child: ListTile(
        contentPadding: CustomTheme.cardInnerPadding,
        title: widget.group.name != null ? Text(widget.group.name!.capitalizeFirstLetter()!) : null,
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!widget.group.description.isNullOrEmpty) Text(widget.group.description!.capitalizeFirstLetter()!),
            const SizedBox(height: 12),
            getUsersWidget(),
          ],
        ),
        onTap: () => FlutterShortcuts.pushPage(context, GroupDetailsPage(user: Provider.of<LoggedUserProvider>(context, listen: false).user, groupOriginal: widget.group)),
        leading: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Radio<String>(
              // activeColor: Theme.of(context).colorScheme.primary, //TODO: Check if necessary, is the color not properly set???
              value: widget.group.id!,
              groupValue: Provider.of<LoggedUserProvider>(context).user.selectedGroup,
              onChanged: (String? value) {
                UserFS.saveLoggedUser(Provider.of<LoggedUserProvider>(context, listen: false).user.copyWith(selectedGroup: widget.group.id)).then((value) {});
              },
            ),
          ],
        ),
      ),
    );
  }

  getUsersWidget() {
    return FutureBuilder<List<UserFS>>(
      future: UserFS.getUsersInGroup(widget.group),
      builder: ((BuildContext context, AsyncSnapshot<List<UserFS>> snapshot) {
        if (snapshot.hasData) {
          // PACKAGE: https://pub.dev/packages/image_stack
          return ImageStack.widgets(
            widgetRadius: 40,
            extraCountBorderColor: Theme.of(context).colorScheme.secondary,
            widgetCount: min(5, snapshot.data!.length),
            totalCount: snapshot.data!.length,
            backgroundColor: Colors.transparent,
            widgetBorderWidth: 0,
            widgetBorderColor: Colors.transparent,
            children: getImagesOfUsers(snapshot.data!),
          );
        }
        if (snapshot.hasError) {
          Text("ERROR:${snapshot.error}");
        }
        if (ConnectionState.waiting == snapshot.connectionState) {
          const Text("Loading...");
        }
        return Text(snapshot.connectionState.toString());
      }),
    );
  }

  List<Widget> getImagesOfUsers(List<UserFS> users) {
    users.sort((a, b) => a.id == Provider.of<LoggedUserProvider>(context, listen: false).user.id ? -1 : 1);
    List<Widget> toReturn = users.map((user) {
      return Tooltip(
        message: user.displayName,
        child: Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Theme.of(context).colorScheme.surfaceVariant,
            border: Border.all(
              color: Color(user.colorSelected),
              width: 2.5,
            ),
          ),
          child: user.photoURL != null
              ? CircleAvatar(
                  backgroundImage: Image.network(user.photoURL!, fit: BoxFit.fill).image,
                )
              : Icon(Icons.person, color: Color(user.colorSelected)),
        ),
      );
    }).toList();
    return toReturn;
  }
}
