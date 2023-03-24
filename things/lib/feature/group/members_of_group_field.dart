import 'package:flutter/material.dart';
import 'package:things/feature/group/model/group_fs.dart';
import 'package:things/l10n/wrapper.dart';
import 'package:things/theme/theme.dart';
import 'package:things/widgets/title_of_card.dart';
import 'package:things/feature/group/stack_images_users_of_group.dart';

class MembersOfGroupField extends StatelessWidget {
  const MembersOfGroupField({required this.originalGroup, required this.onMembersUpdated, Key? key}) : super(key: key);

  final Function(List<String> finalSelectedUsers) onMembersUpdated;
  final GroupFS originalGroup;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      color: ThemeCustom.colorScheme(context).surfaceVariant,
      child: Padding(
        padding: ThemeCustom.paddingInnerCard,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TitleOfCard(title: localizedText(context).member(2)),
            StackImagesUsersOfGroup(group: originalGroup, onUpdateUsers: (val) => onMembersUpdated(val)),
          ],
        ),
      ),
    );
  }
}
