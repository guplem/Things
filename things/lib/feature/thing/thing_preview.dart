import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "package:flutter_linkify/flutter_linkify.dart";
import "package:intl/intl.dart";
import "package:things/feature/dependency/model/dependency_fs.dart";
import "package:things/feature/duration/duration_helper.dart";
import "package:things/feature/importance/importance_helper.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/feature/thing/thing_helper.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/router/app_router.gr.dart";
import "package:things/theme/theme_custom.dart";
import "package:things/flutter_essentials/library.dart";
import "package:url_launcher/url_launcher.dart";

class ThingPreview extends StatelessWidget {
  const ThingPreview({required this.thing, this.bidirectionalDependencies, Key? key, this.onTap}) : super(key: key);

  final ThingFS thing;
  final Set<DependencyFS>? bidirectionalDependencies;
  final Function()? onTap;

  @override
  Widget build(BuildContext context) {
    // Debug.logWarning(thing.deletionDate != null, "Showing a ThingPreview of a thing that has been deleted: '${thing.id}', ThingTrashPreview should be used instead.");
    bool notFinished = !thing.temporallyOrFullyFinished();

    return Hero(
      tag: "thing-${thing.id ?? thing.creationId}", // creationId used just to have a unique "hero tag". If no thing.id exists, forget about "hero" animations
      child: FilledCard(
        onTap: onTap != null ? () => onTap!() : () => context.router.navigate(ThingRoute(thing: thing, thingId: thing.id!, groupId: thing.groupId)),
        child: Column(
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: double.infinity,
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    runAlignment: WrapAlignment.spaceBetween,
                    spacing: ThemeCustom.spaceHorizontal,
                    runSpacing: ThemeCustom.spaceVertical,
                    children: [
                      if (thing.blocked() && notFinished) thingPropertyChip(context, icon: Icons.hourglass_top_rounded, text: "blocked", tooltip: null),
                      getStatusChip(context),
                      if (thing.deadline != null && !thing.temporallyOrFullyFinished()) thingPropertyChip(context, icon: Icons.calendar_month_rounded, text: DateFormat.yMMMMd().add_Hm().format(thing.deadline!)),
                      Wrap(
                        spacing: ThemeCustom.spaceHorizontal,
                        runSpacing: ThemeCustom.spaceVertical,
                        children: [
                          if (notFinished) thingPropertyChip(context, icon: Icons.timer_rounded, text: getDurationText(context, thing.durationMin, thing.durationMax)),
                          if (notFinished) thingPropertyChip(context, icon: thing.importance < 0.3 ? Icons.local_cafe_rounded : Icons.priority_high_rounded, text: getImportanceText(context, thing.importance)),
                        ],
                      )
                    ],
                  ),
                ),
                const Gap.verticalNewSection(),
                Linkify(
                  text: thing.name?.capitalizeFirstLetter() ?? "",
                  style: ThemeCustom.textTheme(context).headlineSmall,
                  linkStyle: ThemeCustom.textTheme(context).headlineSmall!.copyWith(color: ThemeCustom.colorScheme(context).tertiary),
                  onOpen: (link) async => launchUrl(Uri.parse(link.url)),
                  options: const LinkifyOptions(removeWww: true),
                  useMouseRegion: true,
                ),
                const Gap.vertical(),
                if (thing.description != null)
                  Linkify(
                    text: thing.description!.capitalizeFirstLetter()!,
                    linkStyle: ThemeCustom.textTheme(context).bodyLarge!.copyWith(color: ThemeCustom.colorScheme(context).tertiary),
                    onOpen: (link) async => launchUrl(Uri.parse(link.url)),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    options: const LinkifyOptions(removeWww: true),
                  ),
                const Gap.vertical(),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget getStatusChip(BuildContext context) {
    int status = thing.notStarted()
        ? 0
        : thing.ongoing()
            ? 1
            : thing.temporallyFinished()
                ? 2
                : thing.fullyFinished()
                    ? 3
                    : -1;

    return thingPropertyChip(
      context,
      icon: status == 0
          ? Icons.play_arrow_rounded
          : status == 1
              ? Icons.play_circle_fill_rounded
              : status == 2
                  ? Icons.hourglass_bottom_rounded
                  : status == 3
                      ? Icons.check_circle_rounded
                      : Icons.error_rounded,
      text: status == 0
          ? localizedText(context).notStarted
          : status == 1
              ? localizedText(context).ongoing
              : status == 2
                  ? localizedText(context).temporallyFinished
                  : status == 3
                      ? localizedText(context).fullyFinished
                      : localizedText(context).error,
      tooltip: status == 0
          ? localizedText(context).notStartedExplanation
          : status == 1
              ? localizedText(context).ongoingExplanation
              : status == 2
                  ? localizedText(context).temporallyFinishedExplanation
                  : status == 3
                      ? localizedText(context).fullyFinishedExplanation
                      : localizedText(context).error,
    );
  }
}
