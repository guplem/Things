import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "package:things/feature/dependency/model/dependency_fs.dart";
import "package:things/feature/auth/logged_user_provider.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/feature/user/model/user_fs.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/router/app_router.gr.dart";
import "package:things/theme/theme.dart";
import "package:things/flutter_essentials/library.dart";

// TODO: Split and create a [ThingPreview] and [ThingTrashPreview]
class ThingPreview extends StatelessWidget {
  const ThingPreview({required this.thing, this.bidirectionalDependencies, Key? key}) : super(key: key);

  final ThingFS thing;
  final Set<DependencyFS>? bidirectionalDependencies;

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: "thing-${thing.id ?? thing.creationId}", // creationId used just to have a unique "hero tag". If no thing.id exists, forget about "hero" animations
      child: FilledCard(
        onTap:
            (thing.deletionDate != null) ? null : () => context.router.push(ThingRoute(thing: thing, thingId: thing.id!, groupId: thing.groupId, dependenciesBidirectional: bidirectionalDependencies)),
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
          ////isThreeLine: true, // Won't work without "subtitle"
          title: !thing.name.isNullOrEmpty ? Text(thing.name!.capitalizeFirstLetter()!) : null,
          // TODO: The subtitle is causing overflow. The solutions i probably going to be creating a fully custom "list tile" to accommodate all the needs of the Thing card
          //subtitle: !thing.description.isNullOrEmpty ? Text(thing.description!.capitalizeFirstLetter()!) : null,
          leading: thing.deletionDate != null
              ? const SizedBox.shrink()
              : Tooltip(
                  message:
                      thing.completionDate == null ? localizedText(context).markAsCompleted : '${localizedText(context).completedOn} "${thing.completionDate!.toLocal().toString().split(".")[0]}"',
                  child: IconButton(
                      padding: EdgeInsets.zero,
                      icon: thing.completionDate == null ? const Icon(Icons.check_box_outline_blank_rounded) : const Icon(Icons.check_box_rounded),
                      onPressed: () => ThingFS.completed(thing: thing)),
                ),
          trailing: getTrailingIcon(context),
        ),
      ),
    );
  }

  Widget getTrailingIcon(BuildContext context) {
    if (thing.deletionDate != null) {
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
                content: Text(localizedText(context).deletePermanentlyWarning(thing.name!)),
                actions: [
                  FilledButton(
                    onPressed: () => context.router.pop(),
                    child: Text(localizedText(context).cancel),
                  ),
                  TextButton(
                    onPressed: () {
                      ThingFS.deleteHard(thing: thing);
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
            onPressed: () => ThingFS.deleteSoftSwitch(thing: thing, forceDeleted: false),
            icon: const Icon(Icons.restore_from_trash_rounded),
          ),
        ],
      );
    }

    var requiredDependencies = DependencyFS.getRequiredDependenciesOf(dependenciesBidirectional: bidirectionalDependencies != null ? bidirectionalDependencies!.toList() : [], thingId: thing.id);

    return thing.completionDate == null
        ? IconButton(
            tooltip: requiredDependencies.isEmpty
                ? (getProvider<LoggedUserProvider>(context, listen: true).user.activeThing == thing.id ? localizedText(context).remove : localizedText(context).setAsActiveThing)
                : "${requiredDependencies.length} ${localizedText(context).requiredDependencies(requiredDependencies.length)}",
            padding: EdgeInsets.zero,
            icon: getProvider<LoggedUserProvider>(context, listen: true).user.activeThing == thing.id
                ? const Icon(Icons.pause_rounded)
                : Icon(requiredDependencies.isEmpty ? Icons.play_arrow_rounded : Icons.play_disabled_rounded),
            onPressed: requiredDependencies.isNotEmpty ? null : () => UserFS.updateActiveThing(newThing: thing, removeActiveThingIfEqualsGivenThing: true))
        : const SizedBox.shrink();
  }
}
