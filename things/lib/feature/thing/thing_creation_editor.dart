import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "package:things/custom_widgets/fields/text_form_field_custom.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/feature/auth/logged_user_provider.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/router/app_router.gr.dart";

class ThingCreationEditor extends StatefulWidget {
  const ThingCreationEditor({Key? key, required this.onCreation, required this.onCancel}) : super(key: key);

  final void Function(Future<ThingFS>) onCreation;
  final void Function() onCancel;

  @override
  State<ThingCreationEditor> createState() => _ThingCreationEditorState();

  static void openInDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(localizedText(context).createNew(localizedText(context).thing(1))),
        content: ThingCreationEditor(
          onCancel: () => context.router.pop(),
          onCreation: (Future<ThingFS> thingFuture) async {
            ThingFS thing = await thingFuture;
            context.router.pop();
            context.router.push(ThingDetailsRoute(thingId: thing.id!, groupId: thing.groupId, thing: thing));
          },
        ),
      ),
    );
  }
}

class _ThingCreationEditorState extends State<ThingCreationEditor> {
  final _nameController = TextEditingController();
  bool creating = false;

  @override
  void initState() {
    super.initState();
    _nameController.addListener(() => setState(() {})); // Para que el botón de guardar se actualice con cualquier actualización del controlador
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
                controller: _nameController,
                label: localizedText(context).name,
              ),
        const Gap.verticalNewSection(),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            TextButton(onPressed: creating ? null : () => widget.onCancel(), child: Text(localizedText(context).cancel)),
            const Gap.horizontal(),
            FilledButton(
              onPressed: (missingGroup || creating || _nameController.text.trim().isNullOrEmpty)
                  ? null
                  : () {
                      setState(() => creating = true);
                      widget.onCreation(ThingFS.create(thing: ThingFS(groupId: LoggedUserProvider.instance.user.selectedGroup!, name: _nameController.text.trim())));
                    },
              child: Text(localizedText(context).createNew(localizedText(context).thing(1))),
            ),
          ],
        ),
      ],
    );
  }
}
