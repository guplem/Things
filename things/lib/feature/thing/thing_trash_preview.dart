import "package:flutter/material.dart";
import "package:flutter/foundation.dart";

import "package:things/feature/thing/data/thing_repository.dart";
import "package:things/feature/thing/data/thing_fs.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/router/app_router.dart";
import "package:things/theme/theme_custom.dart";
import "package:things/flutter_essentials/library.dart";

class ThingTrashPreview extends StatefulWidget {
  const ThingTrashPreview({required this.thingId, super.key});

  final String thingId;

  @override
  State<ThingTrashPreview> createState() => _ThingTrashPreviewState();
}

class _ThingTrashPreviewState extends State<ThingTrashPreview> {
  late final ValueListenable<ThingFS?> _thingListenable;

  @override
  void initState() {
    super.initState();
    _thingListenable = ThingRepository().dataNotifiersOf([widget.thingId]).first;
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThingFS?>(
      valueListenable: _thingListenable,
      builder: (context, thing, _) {
        if (thing == null) {
          return kDebugMode ? const Text("TODO: Loading...") : const Center(child: CircularProgressIndicator());
        }

        Debug.logWarningIf(thing.deletionDate == null, "Showing a ThingTrashPreview of a thing that has not been deleted: '${thing.id}', ThingPreview should be used instead.");

        return Hero(
          tag: "thing-${thing.id ?? thing.creationId}",
          child: FilledCard(
            child: ListTile(
              // Space between leading and title/subtitle
              horizontalTitleGap: ThemeCustom.spaceHorizontal,
              // Space between title/subtitle and top/bottom edges
              minVerticalPadding: 0,
              // Minimum size of the leading widget
              minLeadingWidth: 0,
              // Padding around the card ListTile
              contentPadding: ThemeCustom.paddingInnerCard,
              title: Text(thing.nameFormatted),
              trailing: _buildTrailingActions(context, thing),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTrailingActions(BuildContext context, ThingFS thing) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: localizedText(context).deletePermanently,
          padding: EdgeInsets.zero,
          onPressed: () => _showDeleteConfirmationDialog(context, thing),
          icon: const Icon(Icons.delete_forever_outlined),
        ),
        IconButton(
          tooltip: localizedText(context).restore,
          padding: EdgeInsets.zero,
          onPressed: () => ThingRepository().deleteSoftSwitch(thing: thing, forceDeleted: false),
          icon: const Icon(Icons.restore_from_trash_rounded),
        ),
      ],
    );
  }

  void _showDeleteConfirmationDialog(BuildContext context, ThingFS thing) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(localizedText(context).warning),
        content: Text(localizedText(context).deletePermanentlyWarning(thing.nameFormatted)),
        actions: [
          FilledButton(
            onPressed: () => AppRouter().maybePop(),
            child: Text(localizedText(context).cancel),
          ),
          TextButton(
            onPressed: () {
              ThingRepository().deleteHard(parentDocumentIds: [thing.groupId], documentIds: {thing.id!});
              AppRouter().maybePop();
            },
            child: Text(localizedText(context).delete),
          ),
        ],
      ),
    );
  }
}
