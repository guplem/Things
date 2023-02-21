import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:things/feature/group/model/group_fs.dart';
import 'package:things/feature/user/logged_user_provider.dart';
import 'package:things/feature/user/model/user_fs.dart';
import 'package:things/feature/group/group_details_page.dart';
import 'package:things/utils/flutter_shortcuts.dart';
import 'package:things/theme/custom_theme.dart';
import 'package:things/utils/extensions/string.dart';
import 'package:things/feature/group/stack_images_users_of_group.dart';

//WARNING: GroupCard should only be used directly under streams (Check other warning in file)
class GroupCard extends StatefulWidget {
  const GroupCard({required this.group, Key? key}) : super(key: key);

  final GroupFS group;

  @override
  State<GroupCard> createState() => _GroupCardState();
}

class _GroupCardState extends State<GroupCard> {

  late GroupFS group;

  @override
  void initState() {
    super.initState();
    group = widget.group;
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      // https://api.flutter.dev/flutter/material/Card-class.html#:~:text=elevated%2C%20filled%20and%20outlined%20types%2C%20as%20described%20in%3A%20https%3A//m3.material.io/components/cards/overview
      color: Theme.of(context).colorScheme.surfaceVariant,
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.all(CustomTheme.spaceVertical / 2),
      // Because it will have the margin of the next card next to it
      child: ListTile(
        horizontalTitleGap: CustomTheme.spaceHorizontal, // Space between leading and title/subtitle
        minVerticalPadding: 0, // Space between title/subtitle and top/bottom edges
        minLeadingWidth: 0, // Minimum size of the leading widget
        contentPadding: CustomTheme.paddingInnerCard, // Padding around the card ListTile
        title: group.name != null ? Text(group.name!.capitalizeFirstLetter()!) : null,
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!group.description.isNullOrEmpty) Text(group.description!.capitalizeFirstLetter()!),
            const SizedBox(height: 12),
            StackImagesUsersOfGroup(group: group, onUpdateUsers: (newMembers) {
              //WARNING: possibilidad de sobreescribir cambios si "group" está desactualizado. Idealmente GroupCard sólo se debería usar dentro de streams (Check other warning in file)
              GroupFS.save(group: group.copyWith(members: newMembers), context: context).then((savedGroup) => setState(() => group = savedGroup! /*TODO: Ensure that this "not null value enforcement (!)" is real and won't break teh app*/));
            }),
          ],
        ),
        onTap: () => FlutterShortcuts.pushPage(context, GroupDetailsPage(user: Provider.of<LoggedUserProvider>(context, listen: false).user, groupOriginal: group)),
        leading: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Radio<String>(
              // activeColor: Theme.of(context).colorScheme.primary, //TODO: Check if necessary, is the color not properly set???
              value: group.id!,
              groupValue: Provider.of<LoggedUserProvider>(context).user.selectedGroup,
              onChanged: (String? value) {
                UserFS.saveLoggedUser(Provider.of<LoggedUserProvider>(context, listen: false).user.copyWith(selectedGroup: group.id), context: context).then((value) {});
              },
            ),
          ],
        ),
      ),
    );
  }



}
