import "package:flutter/material.dart";
import "package:things/custom_widgets/library.dart";
import "package:things/feature/need/data/need_repository.dart";
import "package:things/feature/need/data/need_fs.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/theme/theme_custom.dart";
import "package:things/flutter_essentials/library.dart";

class NeedPreview extends StatefulWidget {
  const NeedPreview({this.need, required this.needId, this.onDelete, super.key});

  final NeedFS? need;
  final String needId;
  final void Function(String)? onDelete;

  @override
  State<NeedPreview> createState() => _NeedPreviewState();
}

class _NeedPreviewState extends State<NeedPreview> {
  NeedFS? need;

  @override
  void initState() {
    super.initState();

    need = widget.need;

    FlutterShortcuts.ensureResourceLoaded<NeedFS>(
      resourceOriginal: need,
      loadFunction: NeedRepository().fetchSingle([widget.needId]).future,
      onceLoaded: (needLoaded) => setState(() => need = needLoaded),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: "need-${widget.need?.id ?? widget.need?.creationId}", // creationId used just to have a unique "hero tag". If no thing.id exists, forget about "hero" animations
      child: FilledCard(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
                child: Padding(
              padding: const EdgeInsets.only(left: ThemeCustom.spaceHorizontal * 0.5),
              child: TitleSection(widget.need?.name ?? "", padded: false),
            )),
            if (widget.onDelete != null)
            IconButton(
              onPressed: (widget.need?.id == null) ? null : () => widget.onDelete!(widget.need!.id!),
              icon: const Icon(Icons.delete_rounded),
              tooltip: localizedText(context).delete,
              color: ThemeCustom.colorScheme(context).error,
            ),
            IconButton(
              icon: const Icon(Icons.edit_rounded),
              onPressed: () => {},
              tooltip: "${localizedText(context).edit} ${localizedText(context).need(1).toLowerCase()}",
            )
          ],
        ),
      ),
    );
  }
}
