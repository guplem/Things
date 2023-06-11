import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "package:things/feature/dependency/model/dependency_fs.dart";
import "package:things/feature/auth/logged_user_provider.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/feature/user/model/user_fs.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/router/app_router.gr.dart";
import "package:things/theme/theme_custom.dart";
import "package:things/flutter_essentials/library.dart";

class ThingPreview extends StatelessWidget {
  const ThingPreview({required this.thing, this.bidirectionalDependencies, Key? key}) : super(key: key);

  final ThingFS thing;
  final Set<DependencyFS>? bidirectionalDependencies;

  @override
  Widget build(BuildContext context) {
    Debug.logWarning(thing.deletionDate != null, "Showing a ThingPreview of a thing that has been deleted: '${thing.id}', ThingTrashPreview should be used instead.");
    bool isFinished = thing.isFinished(date: DateTime.now());
    bool needsWork = !thing.isCompletedForNow();
    return Hero(
      tag: "thing-${thing.id ?? thing.creationId}", // creationId used just to have a unique "hero tag". If no thing.id exists, forget about "hero" animations
      child: FilledCard(
        onTap: () => context.router.navigate(ThingRoute(thing: thing, thingId: thing.id!, groupId: thing.groupId, dependenciesBidirectional: bidirectionalDependencies)),
        child: ListTile(
          enabled: !isFinished,
          leading: !isFinished ? (needsWork ? null : const Icon(Icons.check_rounded)) : const Icon(Icons.check_circle_rounded),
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
          // The subtitle is causing overflow. The solutions is probably going to be creating a fully custom "list tile" to accommodate all the needs of the Thing card
          // subtitle: !thing.description.isNullOrEmpty ? Text(thing.description!.capitalizeFirstLetter()!) : null,
          ////isThreeLine: true, // Won't work without "subtitle"

          // Removed after Switch to array of completion dates
          // leading: Tooltip(
          //   message: thing.completionDate == null ? localizedText(context).markAsCompleted : '${localizedText(context).completedOn} "${thing.completionDate!.toLocal().toString().split(".")[0]}"',
          //   child: IconButton(
          //       padding: EdgeInsets.zero,
          //       icon: thing.completionDate == null ? const Icon(Icons.check_box_outline_blank_rounded) : const Icon(Icons.check_box_rounded),
          //       onPressed: () => ThingFS.completedNow(thing: thing)),
          // ),
          trailing: getTrailingIcon(context, needsWork),
        ),
      ),
    );
  }

  Widget getTrailingIcon(BuildContext context, bool needsWork) {
    var requiredDependencies = DependencyFS.getRequiredDependenciesOf(dependenciesBidirectional: bidirectionalDependencies != null ? bidirectionalDependencies!.toSet() : {}, thingId: thing.id);

    return needsWork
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
