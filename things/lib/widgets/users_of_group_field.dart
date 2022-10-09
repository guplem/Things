import 'package:flutter/material.dart';
import 'package:things/models/group_fs.dart';
import 'package:things/theme/custom_theme.dart';
import 'package:things/widgets/title_of_card.dart';
import 'package:things/widgets/stack_images_users_of_group.dart';

class UsersOfGroupField extends StatelessWidget {
  const UsersOfGroupField({
    Key? key,
    required this.originalGroup,
  }) : super(key: key);

  final GroupFS originalGroup;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      color: Theme.of(context).colorScheme.surfaceVariant,
      child: Padding(
        padding: CustomTheme.cardInnerPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const TitleOfCard(title: "Members"),
            StackImagesUsersOfGroup(group: originalGroup),
          ],
        ),
      ),
    );
  }
}
