import "package:cloud_firestore/cloud_firestore.dart";
import "package:flutter/material.dart";
import "package:things/global/widgets/fields/text_form_field_custom.dart";
import "package:things/feature/need/data/need_repository.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/router/app_router.dart";
import "package:things/feature/need/data/need_fs.dart";

class NeedCreation extends StatefulWidget {
  const NeedCreation({super.key, required this.onCreation, required this.onCancel});

  final void Function(Future<NeedFS>) onCreation;
  final void Function() onCancel;

  @override
  State<NeedCreation> createState() => _NeedCreationState();

  static void openInDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(localizedText(context).createNewMasc(localizedText(context).need(1))),
        content: NeedCreation(
          onCancel: () => AppRouter().maybePop(),
          onCreation: (Future<NeedFS> needFuture) async {
            NeedFS need = await needFuture;
            AppRouter().maybePop();
            Debug.logDev("Need created, pop triggered: ${need.name}");
            // AppRouter().navigate(NeedRoute(needId: need.id!, need: need));
          },
        ),
      ),
    );
  }
}

class _NeedCreationState extends State<NeedCreation> {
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
              onPressed: (creating || name.trimAndSetNullIfEmpty == null)
                  ? null
                  : () async {
                      setState(() => creating = true);
                      final Query<NeedFS> queryCreatedNeed = await NeedRepository().set(objects: {NeedFS(name: name!.trimAndSetNullIfEmpty!)});
                      // Debug.log("Obtained Query of created need: $queryCreatedNeed");
                      final Set<NeedFS> createdThings = await queryCreatedNeed.future<NeedFS>();
                      // Debug.log("Created need: ${createdThings.map((e) => e.id).join(", ")}");
                      widget.onCreation(Future.value(createdThings.first));
                    },
              child: Text(localizedText(context).createNewMasc(localizedText(context).need(1))),
            ),
          ],
        ),
      ],
    );
  }
}
