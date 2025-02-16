import "package:flutter/material.dart";
import "package:things/custom_widgets/fields/text_form_field_custom.dart";
import "package:things/feature/auth/logged_user_service.dart";
import "package:things/feature/group/data/group_repository.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/router/app_router.dart";
import "package:things/router/app_router.gr.dart";
import "package:things/feature/group/data/group_fs.dart";

class GroupCreation extends StatefulWidget {
  const GroupCreation({super.key, required this.onCreation, required this.onCancel});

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
          onCancel: () => AppRouter().maybePop(),
          onCreation: (Future<GroupFS> groupFuture) async {
            GroupFS group = await groupFuture;
            AppRouter().maybePop();
            AppRouter().navigate(GroupRoute(groupId: group.id!));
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
                      final queryCreatedGroup = await GroupRepository().set(objects: {
                        GroupFS(name: name?.trimAndSetNullIfEmpty, members: {LoggedUserService().userNotifier.value!.id!})
                      });
                      // Debug.log("Obtained Query of created group: $queryCreatedNeed");
                      final Set<GroupFS> createdThings = await queryCreatedGroup.future<GroupFS>();
                      // Debug.log("Created group: ${createdThings.map((e) => e.id).join(", ")}");
                      widget.onCreation(Future.value(createdThings.first));
                    },
              child: Text(localizedText(context).createNewMasc(localizedText(context).group(1))),
            ),
          ],
        ),
      ],
    );
  }
}
