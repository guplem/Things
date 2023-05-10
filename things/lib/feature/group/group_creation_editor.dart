import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "package:things/custom_widgets/fields/text_form_field_custom.dart";
import "package:things/feature/auth/logged_user_provider.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/router/app_router.gr.dart";
import "package:things/feature/group/model/group_fs.dart";

class GroupCreationEditor extends StatefulWidget {
  const GroupCreationEditor({Key? key, required this.onCreation, required this.onCancel}) : super(key: key);

  final void Function(Future<GroupFS>) onCreation;
  final void Function() onCancel;

  @override
  State<GroupCreationEditor> createState() => _GroupCreationEditorState();

  static void openInDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(localizedText(context).createNew(localizedText(context).group(1))),
        content: GroupCreationEditor(
          onCancel: () => context.router.pop(),
          onCreation: (Future<GroupFS> groupFuture) async {
            GroupFS group = await groupFuture;
            context.router.pop();
            context.router.push(GroupRoute(groupId: group.id!, group: group));
          },
        ),
      ),
    );
  }
}

class _GroupCreationEditorState extends State<GroupCreationEditor> {
  String? name;
  bool creating = false;

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    String? group = LoggedUserProvider.instance.user.selectedGroup;
    bool missingGroup = group == null;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        missingGroup
            ? Text(localizedText(context).noSomethingHasBeenSelected(localizedText(context).group(1)))
            : TextFormFieldCustom(
                enabled: !creating,
                onUpdate: (text) => setState(() => name = text),
                label: localizedText(context).name,
              ),
        const Gap.verticalNewSection(),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            TextButton(onPressed: creating ? null : () => widget.onCancel(), child: Text(localizedText(context).cancel)),
            const Gap.horizontal(),
            FilledButton(
              onPressed: (missingGroup || creating || name.isNullOrEmpty)
                  ? null
                  : () {
                      setState(() => creating = true);
                      widget.onCreation(GroupFS.create(group: GroupFS(name: (name ?? "").trim(), members: {LoggedUserProvider.instance.user.id!})));
                    },
              child: Text(localizedText(context).createNew(localizedText(context).thing(1))),
            ),
          ],
        ),
      ],
    );
  }
}
