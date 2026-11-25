import "package:flutter/material.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/module/thing/data/thing_fs.dart";
import "package:things/module/thing/data/thing_repository.dart";
import "package:things/router/app_router.dart";
import "package:things/router/app_router.gr.dart";
import "package:things/theme/theme_custom.dart";

/// Warns the user if circular dependencies have been created.
/// Returns true if circular dependencies were found and a warning was shown.
Future<bool> warnIfCircularDependencies(BuildContext context, ThingFS updatedThing) async {
  if (updatedThing.hasCircularDependencies(allThings: ThingRepository().rawData)) {
    // Show alert dialog alerting of the issue
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(localizedText(context).warning),
        content: Text(localizedText(context).circularDependenciesHaveBeenCreated),
        actions: [TextButton(onPressed: () => AppRouter().maybePop(), child: Text(localizedText(context).accept))],
      ),
    );
    return true;
  }
  return false;
}

/// Warns the user if dependencies will be eternally blocked because they require this thing to be fully finished,
/// but this thing cannot be fully finished.
/// Returns true if problematic dependencies were found and a warning was shown.
Future<bool> warnIfDependencyWillBeEternallyBlocked(BuildContext context, ThingFS updatedThing) async {
  var problematicDependencies = updatedThing.getDependenciesThatAreRequiredToBeFullyFinishedButCannotBeFullyFinished(
    allThings: ThingRepository().rawData,
  );

  if (problematicDependencies.isNotEmpty) {
    // Show alert dialog warning of the issue
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(localizedText(context).warning),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(localizedText(context).hasDependenciesThatAreRequiredToBeFullyFinishedButCannotBeFullyFinished),
            const Gap.verticalNewSection(),
            Text("${localizedText(context).thing(2)}:"),
            const Gap.vertical(),
            ...problematicDependencies.entries.map(
              (entry) => MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  onTap: () => AppRouter().navigate(ThingRoute(thingId: entry.value.id!, groupId: entry.value.groupId)),
                  child: Text("• ${entry.value.nameFormatted}", style: ThemeCustom.textTheme(context).bodyMedium),
                ),
              ),
            ),
          ],
        ),
        actions: [TextButton(onPressed: () => AppRouter().maybePop(), child: Text(localizedText(context).accept))],
      ),
    );
    return true;
  }
  return false;
}

/// Warns the user if dependants will be eternally blocked because they require this thing to be fully finished,
/// but this thing cannot be fully finished.
/// Returns true if problematic dependants were found and a warning was shown.
Future<bool> warnIfDependantWillBeEternallyBlocked(BuildContext context, ThingFS updatedThing) async {
  var problematicDependants = updatedThing.getDependantsBlockedBecauseRequireThisThingToBeFullyFinished(allThings: ThingRepository().rawData);

  if (problematicDependants.isNotEmpty) {
    // Show alert dialog warning of the issue
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(localizedText(context).warning),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(localizedText(context).hasDependantsBlockedBecauseRequireThisThingToBeFullyFinished),
            const Gap.verticalNewSection(),
            Text("${localizedText(context).thing(2)}:"),
            const Gap.vertical(),
            ...problematicDependants.entries.map(
              (entry) => MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  onTap: () => AppRouter().navigate(ThingRoute(thingId: entry.value.id!, groupId: entry.value.groupId)),
                  child: Text("• ${entry.value.nameFormatted}", style: ThemeCustom.textTheme(context).bodyMedium),
                ),
              ),
            ),
          ],
        ),
        actions: [TextButton(onPressed: () => AppRouter().maybePop(), child: Text(localizedText(context).accept))],
      ),
    );
    return true;
  }
  return false;
}
