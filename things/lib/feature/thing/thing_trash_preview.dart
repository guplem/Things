import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "package:things/feature/dependency/data/dependency_fs.dart";
import "package:things/feature/thing/data/thing_repository.dart";
import "package:things/feature/thing/data/thing_fs.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/theme/theme_custom.dart";
import "package:things/flutter_essentials/library.dart";

class ThingTrashPreview extends StatelessWidget {
  const ThingTrashPreview({required this.thing, this.bidirectionalDependencies, Key? key}) : super(key: key);

  final ThingFS thing;
  final Set<DependencyFS>? bidirectionalDependencies;

  @override
  Widget build(BuildContext context) {
    Debug.logWarning(thing.deletionDate == null, "Showing a ThingTrashPreview of a thing that has not been deleted: '${thing.id}', ThingPreview should be used instead.");

    return Hero(
      tag: "thing-${thing.id ?? thing.creationId}", // creationId used just to have a unique "hero tag". If no thing.id exists, forget about "hero" animations
      child: FilledCard(
        child: ListTile(
          mouseCursor: SystemMouseCursors.click,
          // Space between leading and title/subtitle
          horizontalTitleGap: ThemeCustom.spaceHorizontal,
          // Space between title/subtitle and top/bottom edges
          minVerticalPadding: 0,
          // Minimum size of the leading widget
          minLeadingWidth: 0,
          // Padding around the card ListTile
          contentPadding: ThemeCustom.paddingInnerCard,
          // title: !thing.name.isNullOrEmpty ? Text(thing.name!.capitalizeFirstLetter()!) : null,
          title: Text(thing.nameFormatted),
          // The subtitle is causing overflow. The solutions i probably going to be creating a fully custom "list tile" to accommodate all the needs of the Thing card
          //subtitle: !thing.description.isNullOrEmpty ? Text(thing.description!.capitalizeFirstLetter()!) : null,
          ////isThreeLine: true, // Won't work without "subtitle"
          trailing: getTrailingIcon(context),
        ),
      ),
    );
  }

  Widget getTrailingIcon(BuildContext context) {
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
                  onPressed: () => context.router.pop(),
                  child: Text(localizedText(context).cancel),
                ),
                TextButton(
                  onPressed: () {
                    ThingRepository().deleteHard(previousDocumentIds: [thing.groupId], documentIds: {thing.id!} );
                    context.router.pop();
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
