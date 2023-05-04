import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "package:provider/provider.dart";
import "package:things/custom_widgets/fields/text_form_field_custom.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/feature/user/logged_user_provider.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/router/app_router.gr.dart";

class ThingCreation extends StatefulWidget {
  const ThingCreation({Key? key, required this.onCreation, required this.onCancel}) : super(key: key);

  final void Function(Future<ThingFS>) onCreation;
  final void Function() onCancel;

  @override
  State<ThingCreation> createState() => _ThingCreationState();

  static void openInDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(localizedText(context).createNew(localizedText(context).thing(1))),
        content: ThingCreation(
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

class _ThingCreationState extends State<ThingCreation> {
  final _nameController = TextEditingController();
  bool creating = false;

  @override
  void initState() {
    super.initState();
    _nameController.addListener(() => setState(() {})); // Para que el botón de guardar se actualice con cualquier actualización del controlador
  }

  @override
  Widget build(BuildContext context) {
    String? group = Provider.of<LoggedUserProvider>(context, listen: true).user.selectedGroup;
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
