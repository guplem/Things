import "package:cloud_firestore/cloud_firestore.dart";
import "package:flutter/material.dart";
import "package:things/global/widgets/fields/text_form_field_custom.dart";
import "package:things/module/group/group_selected_editor.dart";
import "package:things/module/thing/data/thing_repository.dart";
import "package:things/module/thing/data/thing_fs.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/router/app_router.dart";
import "package:things/router/app_router.gr.dart";
import "package:things_core/things_core.dart" show ThingMutations;

class ThingCreation extends StatefulWidget {
  const ThingCreation({super.key, required this.onCreation, required this.onCancel, required this.groupOfThing});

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
          onCancel: () => AppRouter().maybePop(),
          onCreation: (Future<ThingFS> thingFuture) async {
            ThingFS thing = await thingFuture;
            AppRouter().maybePop();
            AppRouter().navigate(ThingRoute(thingId: thing.id!, groupId: thing.groupId));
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
    super.initState();
    selectedGroupId = widget.groupOfThing;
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
                      ThingFS thing = ThingMutations.create(groupId: selectedGroupId!, name: name, now: DateTime.now());

                      final Query<ThingFS> queryOfCreatedThings = await ThingRepository().set(
                        objects: {thing},
                        parentDocumentIds: [selectedGroupId!],
                      );
                      // Debug.log("Obtained Query of created things: $queryOfCreatedThings");
                      final Set<ThingFS> createdThings = await queryOfCreatedThings.future<ThingFS>();
                      // Debug.log("Created things: ${createdThings.map((e) => e.id).join(", ")}");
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
