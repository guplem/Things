import "package:auto_route/auto_route.dart";
import "package:cloud_firestore/cloud_firestore.dart";
import "package:flutter/material.dart";
import "package:things/custom_widgets/fields/text_form_field_custom.dart";
import "package:things/feature/group/group_selected_editor.dart";
import "package:things/feature/thing/data/thing_repository.dart";
import "package:things/feature/thing/data/thing_fs.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/router/app_router.gr.dart";

class ThingCreation extends StatefulWidget {
  const ThingCreation({Key? key, required this.onCreation, required this.onCancel, required this.groupOfThing}) : super(key: key);

  final void Function(Future<ThingFS>) onCreation;
  final void Function() onCancel;
  final String? groupOfThing;

  @override
  State<ThingCreation> createState() => _ThingCreationState();

  static void openInDialog(BuildContext context, {String? groupOfThing}) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(localizedText(context).createNewFem(localizedText(context).thing(1))),
        content: ThingCreation(
          groupOfThing: groupOfThing,
          onCancel: () => context.router.pop(),
          onCreation: (Future<ThingFS> thingFuture) async {
            ThingFS thing = await thingFuture;
            context.router.pop();
            context.router.navigate(ThingRoute(thingId: thing.id!, groupId: thing.groupId, thing: thing));
          },
        ),
      ),
    );
  }
}

class _ThingCreationState extends State<ThingCreation> {
  String? name;
  bool creating = false;
  String? selectedGroupId;

  @override
  void initState() {
    selectedGroupId = widget.groupOfThing;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GroupSelectedEditor(onUpdate: (String newId) => setState(() => selectedGroupId = newId), initialValue: selectedGroupId),
        const Gap.vertical(),
        TextFormFieldCustom(
          initialValue: null,
          enabled: !creating,
          onUpdate: (text) => setState(() => name = text),
          label: localizedText(context).name,
          autofocus: selectedGroupId != null,
        ),
        const Gap.verticalNewSection(),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            TextButton(onPressed: creating ? null : () => widget.onCancel(), child: Text(localizedText(context).cancel)),
            const Gap.horizontal(),
            FilledButton(
              onPressed: (creating || name.isNullOrEmpty || selectedGroupId == null)
                  ? null
                  : () async {
                      setState(() => creating = true);
                      ThingFS thing = ThingFS(groupId: selectedGroupId!, name: name?.trimAndSetNullIfEmpty);

                      final Query<ThingFS> queryOfResults = await ThingRepository().set(objects: {thing}, previousDocumentIds: [selectedGroupId!]);
                      Debug.log("Obtained Query of results: $queryOfResults");
                      final Set<ThingFS> createdThings = await queryOfResults.future<ThingFS>();
                      Debug.log("Created things: ${createdThings.map((e) => e.id).join(", ")}");
                      widget.onCreation(Future.value(createdThings.first));
                    },
              child: Text(localizedText(context).createNewFem(localizedText(context).thing(1))),
            ),
          ],
        ),
      ],
    );
  }
}
