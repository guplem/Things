import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "package:things/custom_widgets/fields/text_form_field_custom.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/feature/auth/logged_user_provider.dart";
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
            context.router.push(ThingRoute(thingId: thing.id!, groupId: thing.groupId, thing: thing));
          },
        ),
      ),
    );
  }
}

class _ThingCreationState extends State<ThingCreation> {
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
                initialValue: null,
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
                      widget.onCreation(ThingFS.create(thing: ThingFS(groupId: LoggedUserProvider.instance.user.selectedGroup!, name: (name ?? "").trim())));
                    },
              child: Text(localizedText(context).createNew(localizedText(context).thing(1))),
            ),
          ],
        ),
      ],
    );
  }
}
