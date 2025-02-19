import "package:flutter/material.dart";
import "package:things/custom_widgets/library.dart";
import "package:things/feature/need/data/need_repository.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/theme/theme_custom.dart";
import "package:things/flutter_essentials/library.dart";

class NeedPreview extends StatefulWidget {
  const NeedPreview({required this.needId, this.onDelete, super.key});

  final String needId;
  final void Function(String)? onDelete;

  @override
  State<NeedPreview> createState() => _NeedPreviewState();
}

class _NeedPreviewState extends State<NeedPreview> {
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
        valueListenable: NeedRepository().dataNotifiersOf([widget.needId]).first,
        builder: (context, need, child) {
          return FilledCard(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(left: ThemeCustom.spaceHorizontal * 0.5),
                    child: TitleSection(need?.name ?? "", padded: false),
                  ),
                ),
                if (widget.onDelete != null)
                  IconButton(
                    onPressed: (need?.id == null) ? null : () => widget.onDelete!(widget.needId),
                    icon: const Icon(Icons.delete_rounded),
                    tooltip: localizedText(context).delete,
                    color: ThemeCustom.colorScheme(context).error,
                  ),
              ],
            ),
          );
        });
  }
}
