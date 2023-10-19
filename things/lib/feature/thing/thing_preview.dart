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
    bool notFinished = !thing.temporallyOrFullyFinished();

    final status = getStatus(thing);
    final statusIcon = getStatusIcon(status);
    final statusText = getStatusText(context, status);
    final statusTooltip = getStatusTooltip(context, status);

    return Hero(
      tag: "thing-${thing.id ?? thing.creationId}", // creationId used just to have a unique "hero tag". If no thing.id exists, forget about "hero" animations
      child: FilledCard(
        onTap: onTap != null ? () => onTap!() : () => context.router.navigate(ThingRoute(thing: thing, thingId: thing.id ?? thing.creationId, groupId: thing.groupId)),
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
                      thingPropertyChip(context, icon: statusIcon, text: statusText, tooltip: statusTooltip),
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

  int getStatus(ThingFS thing) {
    if (thing.notStarted()) return 0;
    if (thing.ongoing()) return 1;
    if (thing.temporallyFinished()) return 2;
    if (thing.fullyFinished()) return 3;
    return -1;
  }

  IconData getStatusIcon(int status) {
    switch (status) {
      case 0:
        return Icons.play_arrow_rounded;
      case 1:
        return Icons.play_circle_fill_rounded;
      case 2:
        return Icons.hourglass_bottom_rounded;
      case 3:
        return Icons.check_circle_rounded;
      default:
        return Icons.error_rounded;
    }
  }

  String getStatusText(BuildContext context, int status) {
    switch (status) {
      case 0:
        return localizedText(context).notStarted;
      case 1:
        return localizedText(context).ongoing;
      case 2:
        return localizedText(context).temporallyFinished;
      case 3:
        return localizedText(context).fullyFinished;
      default:
        return localizedText(context).error;
    }
  }

  String getStatusTooltip(BuildContext context, int status) {
    switch (status) {
      case 0:
        return localizedText(context).notStartedExplanation;
      case 1:
        return localizedText(context).ongoingExplanation;
      case 2:
        return localizedText(context).temporallyFinishedExplanation;
      case 3:
        return localizedText(context).fullyFinishedExplanation;
      default:
        return localizedText(context).error;
    }
  }

}
