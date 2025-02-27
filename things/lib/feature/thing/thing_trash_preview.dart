import "package:flutter/material.dart";
import "package:flutter/foundation.dart";

import "package:things/feature/thing/data/thing_repository.dart";
import "package:things/feature/thing/data/thing_fs.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/router/app_router.dart";
import "package:things/theme/theme_custom.dart";
import "package:things/flutter_essentials/library.dart";

class ThingTrashPreview extends StatelessWidget {
  const ThingTrashPreview({required this.thingId, super.key});

  final String thingId;

  @override
  Widget build(BuildContext context) {
    ValueListenable<ThingFS?> thingListenable = ThingRepository().dataNotifiersOf([thingId]).first;

    return ValueListenableBuilder<ThingFS?>(
      valueListenable: thingListenable,
      builder: (context, thing, _) {
        if (thing == null) {
          // TODO: Loading state
          return kDebugMode ? const Text("TODO: Loading...") : const SizedBox();
        }

        Debug.logWarningIf(thing.deletionDate == null, "Showing a ThingTrashPreview of a thing that has not been deleted: '${thing.id}', ThingPreview should be used instead.");

        return Hero(
          tag: "thing-${thing.id ?? thing.creationId}", // creationId used just to have a unique "hero tag". If no thing.id exists, forget about "hero" animations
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
              trailing: getTrailingIcon(context, thing),
            ),
          ),
        );
      },
    );
  }

  Widget getTrailingIcon(BuildContext context, ThingFS thing) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: localizedText(context).deletePermanently,
          padding: EdgeInsets.zero,
          onPressed: () => showDialog(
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
          ),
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
}
