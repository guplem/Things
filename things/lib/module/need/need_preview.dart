import "package:flutter/material.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/global/widgets/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/module/need/data/need_fs.dart";
import "package:things/module/need/data/need_repository.dart";
import "package:things/router/app_router.dart";
import "package:things/router/app_router.gr.dart";
import "package:things/theme/app_icons.dart";
import "package:things/theme/theme_custom.dart";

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
    return ValueListenableBuilder<NeedFS?>(
      valueListenable: NeedRepository().get([widget.needId]).first,
      builder: (context, need, child) {
        return FilledCard(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: ThemeCustom.spaceHorizontal * 0.5),
                  child: TitleSection(need?.nameFormatted ?? "", padded: false),
                ),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(AppIcons.edit),
                    onPressed: (need?.id == null) ? null : () => AppRouter().navigate(NeedRoute(needId: widget.needId)),
                    tooltip: "${localizedText(context).edit} ${localizedText(context).need(1).toLowerCase()}",
                  ),
                  if (widget.onDelete != null)
                    IconButton(
                      onPressed: (need?.id == null) ? null : () => widget.onDelete!(widget.needId),
                      icon: const Icon(AppIcons.delete),
                      tooltip: localizedText(context).delete,
                      color: ThemeCustom.colorScheme(context).error,
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}
