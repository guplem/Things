import 'package:flutter/material.dart';
import 'package:things/models/group_fs.dart';
import 'package:things/theme/custom_theme.dart';
import 'package:things/widgets/users_of_group.dart';

class UsersOfGroupManager extends StatelessWidget {
  const UsersOfGroupManager({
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
            Text("Members", style: Theme.of(context).textTheme.headlineSmall,),
            const SizedBox(height: CustomTheme.paddingBetweenCards),
            UsersOfGroup(group: originalGroup),
          ],
        ),
      ),
    );
  }
}
