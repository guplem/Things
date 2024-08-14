import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "package:things/custom_widgets/fields/text_form_field_custom.dart";
import "package:things/feature/auth/logged_user_provider.dart";
import "package:things/feature/group/data/group_repository.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/router/app_router.gr.dart";
import "package:things/feature/group/data/group_fs.dart";

class GroupCreation extends StatefulWidget {
  const GroupCreation({Key? key, required this.onCreation, required this.onCancel}) : super(key: key);

  final void Function(Future<GroupFS>) onCreation;
  final void Function() onCancel;

  @override
  State<GroupCreation> createState() => _GroupCreationState();

  static void openInDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(localizedText(context).createNewMasc(localizedText(context).group(1))),
        content: GroupCreation(
          onCancel: () => context.router.pop(),
          onCreation: (Future<GroupFS> groupFuture) async {
            GroupFS group = await groupFuture;
            context.router.pop();
            context.router.navigate(GroupRoute(groupId: group.id!, group: group));
          },
        ),
      ),
    );
  }
}

class _GroupCreationState extends State<GroupCreation> {
  String? name;
  bool creating = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        TextFormFieldCustom(
          initialValue: null,
          enabled: !creating,
          onUpdate: (text) => setState(() => name = text),
          label: localizedText(context).name,
          autofocus: true,
        ),
        const Gap.verticalNewSection(),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            TextButton(onPressed: creating ? null : () => widget.onCancel(), child: Text(localizedText(context).cancel)),
            const Gap.horizontal(),
            FilledButton(
              onPressed: (creating || name.isNullOrEmpty)
                  ? null
                  : () async {
                      setState(() => creating = true);
                      final queryCreatedGroups = await GroupRepository().set(objects: { GroupFS(name: name?.trimAndSetNullIfEmpty, members: {LoggedUserProvider.instance.user.id!})});
                      widget.onCreation((await queryCreatedGroups.future()).first);
                    },
              child: Text(localizedText(context).createNewMasc(localizedText(context).group(1))),
            ),
          ],
        ),
      ],
    );
  }
}
