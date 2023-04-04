import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:things/feature/dependency/model/dependency_fs.dart';
import 'package:things/feature/user/logged_user_provider.dart';
import 'package:things/feature/thing/model/thing_fs.dart';
import 'package:things/feature/user/model/user_fs.dart';
import 'package:things/l10n/wrapper.dart';
import 'package:things/router/app_router.gr.dart';
import 'package:things/theme/theme.dart';
import 'package:things/utils/extensions/string.dart';

class ThingCard extends StatelessWidget {

  /// This is the constructor for the [ThingCard] widget.
  /// If no bidirectionalDependencies is provided, the "onTap" will be disabled.
  const ThingCard({required this.thing, this.bidirectionalDependencies, Key? key}) : super(key: key);

  final ThingFS thing;
  final Set<DependencyFS>? bidirectionalDependencies;

  @override
  Widget build(BuildContext context) {

    // return SizedBox(height: 100,child: Placeholder(),);

    return Card(
      elevation: 0,
      // https://api.flutter.dev/flutter/material/Card-class.html#:~:text=elevated%2C%20filled%20and%20outlined%20types%2C%20as%20described%20in%3A%20https%3A//m3.material.io/components/cards/overview
      color: ThemeCustom.colorScheme(context).surfaceVariant,
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.all(ThemeCustom.spaceBetweenCards / 2),
      // Because it will have the margin of the next card next to it
      child: ListTile(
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
        onTap: (bidirectionalDependencies == null || thing.deletionDate != null) ? null : () => context.router.push(ThingDetailsRoute(thingOriginal: thing, thingId: thing.id, dependenciesBidirectionalOriginal: bidirectionalDependencies!)),
        leading: thing.deletionDate != null ? const SizedBox.shrink() : Tooltip(
          message: thing.completionDate == null ? localizedText(context).markAsCompleted : '${localizedText(context).completedOn} "${thing.completionDate!.toLocal().toString().split(".")[0]}"',
          child: IconButton(
              padding: EdgeInsets.zero,
              icon: thing.completionDate == null ? const Icon(Icons.check_box_outline_blank_rounded) : const Icon(Icons.check_box_rounded),
              onPressed: () => ThingFS.completed(context, thing: thing)),
        ),
        trailing: getTrailingIcon(context),
      ),
    );
  }

  getTrailingIcon(BuildContext context) {

    if (thing.deletionDate != null) {
      return IconButton(
          tooltip: localizedText(context).restore,
          padding: EdgeInsets.zero,
          icon: const Icon(Icons.restore_from_trash_rounded),
          onPressed: () => ThingFS.delete(context, thing: thing, forceDeletedTo: false));
    }

    var requiredDependencies = DependencyFS.getRequiredDependenciesOf(dependenciesBidirectional: bidirectionalDependencies != null ? bidirectionalDependencies!.toList() : [], thing: thing);

    return thing.completionDate == null
        ? IconButton(
        tooltip: requiredDependencies.isEmpty
            ? localizedText(context).setAsActiveThing
            : "${requiredDependencies.length} ${localizedText(context).requiredDependencies(requiredDependencies.length)}",
        padding: EdgeInsets.zero,
        icon: Provider.of<LoggedUserProvider>(context).user.activeThing == thing.id ? const Icon(Icons.pause_rounded) : const Icon(Icons.play_arrow_rounded),
        onPressed: requiredDependencies.isNotEmpty ? null : () => UserFS.trySetRemoveOrSwitchSelectedThingOnLoggedUser(context: context, newThing: thing))
        : const SizedBox.shrink();
  }
}
