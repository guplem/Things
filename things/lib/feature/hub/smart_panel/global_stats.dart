import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "package:things/feature/duration/duration_editor.dart";
import "package:things/feature/duration/duration_helper.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/prioritization_algorithm.dart";
import "package:things/router/app_router.gr.dart";
import "package:things/theme/theme_custom.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";

class GlobalStats extends StatelessWidget {
  const GlobalStats({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Set<ThingFS> thingsToDo = PrioritizationAlgorithm.getThingsToDo(includeOnlyThoseThatCanBeDoneAtGivenDate: false);
    List<Set<ThingFS>> thingsByImportance = getThingsQuantityByImportance(thingsToDo);
    List<Set<ThingFS>> thingsByDuration = getThingsQuantityByDuration(thingsToDo);

    return CustomCard(
      elevation: 0,
      color: ThemeCustom.colorScheme(context).primaryContainer,
      textColor: ThemeCustom.colorScheme(context).onPrimaryContainer,
      child: Column(children: [
        // Text(localizedText(context).thingsThatCanBeDoneNow),
        const Gap.vertical(),
        Wrap(
          alignment: WrapAlignment.spaceEvenly,
          runAlignment: WrapAlignment.spaceEvenly,
          children: [
            thingQuantity(
              context,
              onTap: () => context.router.navigate(ThingsRoute(includeIfCanNotBeDoneRightNow: true, includeIfCompletedForNow: false, importanceMin: 0.75, importanceMax: 1.25)),
              quantity: thingsByImportance[3].length,
              title: localizedText(context).importanceMaxFem(thingsByImportance[3].length),
            ),
            thingQuantity(
              context,
              onTap: () => context.router.navigate(ThingsRoute(includeIfCanNotBeDoneRightNow: true, includeIfCompletedForNow: false, importanceMin: 0.5, importanceMax: 0.75)),
              quantity: thingsByImportance[2].length,
              title: localizedText(context).importanceMidFem(thingsByImportance[2].length),
            ),
            thingQuantity(
              context,
              onTap: () => context.router.navigate(ThingsRoute(includeIfCanNotBeDoneRightNow: true, includeIfCompletedForNow: false, importanceMin: 0.25, importanceMax: 0.5)),
              quantity: thingsByImportance[1].length,
              title: localizedText(context).importanceMinFem(thingsByImportance[1].length),
            ),
            thingQuantity(
              context,
              onTap: () => context.router.navigate(ThingsRoute(includeIfCanNotBeDoneRightNow: true, includeIfCompletedForNow: false, importanceMin: -0.25, importanceMax: 0.25)),
              quantity: thingsByImportance[0].length,
              title: localizedText(context).importanceNoneFem(thingsByImportance[0].length),
            ),
          ],
        ),
        const Gap.vertical(),
        Wrap(
          alignment: WrapAlignment.spaceEvenly,
          runAlignment: WrapAlignment.spaceEvenly,
          children: [
            thingQuantity(
              context,
              onTap: () => context.router.navigate(ThingsRoute(
                  includeIfCanNotBeDoneRightNow: true,
                  includeIfCompletedForNow: false,
                  durationMin: Duration(minutes: DurationEditor.minDurations[3]),
                  durationMax: DurationEditor.maxDurations[3] == null ? null : Duration(minutes: DurationEditor.maxDurations[3]!))),
              quantity: thingsByDuration[3].length,
              title: getDurationText(context, Duration(minutes: DurationEditor.minDurations[3]), DurationEditor.maxDurations[3] != null ? Duration(minutes: DurationEditor.maxDurations[3]!) : null),
            ),
            thingQuantity(
              context,
              onTap: () => context.router.navigate(ThingsRoute(
                  includeIfCanNotBeDoneRightNow: true,
                  includeIfCompletedForNow: false,
                  durationMin: Duration(minutes: DurationEditor.minDurations[2]),
                  durationMax: DurationEditor.maxDurations[2] == null ? null : Duration(minutes: DurationEditor.maxDurations[2]!))),
              quantity: thingsByDuration[2].length,
              title: getDurationText(context, Duration(minutes: DurationEditor.minDurations[2]), DurationEditor.maxDurations[2] != null ? Duration(minutes: DurationEditor.maxDurations[2]!) : null),
            ),
            thingQuantity(
              context,
              onTap: () => context.router.navigate(ThingsRoute(
                  includeIfCanNotBeDoneRightNow: true,
                  includeIfCompletedForNow: false,
                  durationMin: Duration(minutes: DurationEditor.minDurations[1]),
                  durationMax: DurationEditor.maxDurations[1] == null ? null : Duration(minutes: DurationEditor.maxDurations[1]!))),
              quantity: thingsByDuration[1].length,
              title: getDurationText(context, Duration(minutes: DurationEditor.minDurations[1]), DurationEditor.maxDurations[1] != null ? Duration(minutes: DurationEditor.maxDurations[1]!) : null),
            ),
            thingQuantity(
              context,
              onTap: () => context.router.navigate(ThingsRoute(
                  includeIfCanNotBeDoneRightNow: true,
                  includeIfCompletedForNow: false,
                  durationMin: Duration(minutes: DurationEditor.minDurations[0]),
                  durationMax: DurationEditor.maxDurations[0] == null ? null : Duration(minutes: DurationEditor.maxDurations[0]!))),
              quantity: thingsByDuration[0].length,
              title: getDurationText(context, Duration(minutes: DurationEditor.minDurations[0]), DurationEditor.maxDurations[0] != null ? Duration(minutes: DurationEditor.maxDurations[0]!) : null),
            ),
          ],
        ),
      ]),
    );
  }

  List<Set<ThingFS>> getThingsQuantityByImportance(Set<ThingFS> thingsToDo) {
    Set<ThingFS> max = {}, mid = {}, min = {}, none = {};
    for (var thing in thingsToDo) {
      if (thing.importance <= 0.25) {
        none.add(thing);
      } else if (thing.importance < 0.5) {
        min.add(thing);
      } else if (thing.importance <= 0.75) {
        mid.add(thing);
      } else {
        max.add(thing);
      }
    }

    return [none, min, mid, max];
  }

  List<Set<ThingFS>> getThingsQuantityByDuration(Set<ThingFS> thingsToDo) {
    Set<ThingFS> short = {}, medium = {}, long = {}, veryLong = {};
    for (var thing in thingsToDo) {
      if ((thing.durationMin.inMinutes) < DurationEditor.minDurations[1]) {
        short.add(thing);
      } else if ((thing.durationMin.inMinutes) < DurationEditor.minDurations[2]) {
        medium.add(thing);
      } else if ((thing.durationMin.inMinutes) < DurationEditor.minDurations[3]) {
        long.add(thing);
      } else {
        veryLong.add(thing);
      }
    }

    return [short, medium, long, veryLong];
  }

  Widget thingQuantity(BuildContext context, {required int quantity, required String title, Function? onTap}) {
    return CustomCard(
      elevation: 0,
      color: ThemeCustom.colorScheme(context).background,
      textColor: ThemeCustom.colorScheme(context).onBackground,
      onTap: onTap == null ? null : () => onTap(),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(quantity.toString(), style: ThemeCustom.textTheme(context).headlineMedium),
          Text(title, style: ThemeCustom.textTheme(context).bodyLarge),
        ],
      ),
    );
  }
}
