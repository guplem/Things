import 'package:flutter/material.dart';
import 'package:things/custom_widgets/library.dart';
import 'package:things/feature/group/model/group_fs.dart';
import "package:things/flutter_essentials/library.dart";
import 'package:things/l10n/wrapper.dart';
import 'package:things/theme/theme.dart';
import 'package:things/feature/group/stack_images_users_of_group.dart';

class MembersOfGroupField extends StatelessWidget {
  const MembersOfGroupField({required this.originalGroup, required this.onMembersUpdated, Key? key}) : super(key: key);

  final Function(List<String> finalSelectedUsers) onMembersUpdated;
  final GroupFS originalGroup;

  @override
  Widget build(BuildContext context) {
    return AreaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TitleOfCard(title: localizedText(context).member(2)),
          StackImagesUsersOfGroup(group: originalGroup, onUpdateUsers: (val) => onMembersUpdated(val)),
        ],
      ),
    );
  }
}
