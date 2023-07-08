import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "package:flutter_linkify/flutter_linkify.dart";
import "package:intl/intl.dart";
import "package:things/feature/dependency/model/dependency_fs.dart";
import "package:things/feature/duration/duration_helper.dart";
import "package:things/feature/priority/priority_helper.dart";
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
    Debug.logWarning(thing.deletionDate != null, "Showing a ThingPreview of a thing that has been deleted: '${thing.id}', ThingTrashPreview should be used instead.");
    bool isFinished = thing.isFinished(date: DateTime.now());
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
                      if (thing.deadline != null) thingPropertyChip(context, icon: Icons.calendar_month_rounded, text: DateFormat.yMMMMd().add_Hm().format(thing.deadline!)),
                      if (!notFinished)
                        thingPropertyChip(context,
                            icon: !isFinished ? Icons.hourglass_top_rounded : Icons.check_circle_rounded, text: !isFinished ? localizedText(context).waiting : localizedText(context).completed),
                      if (thing.deadline == null && notFinished) const SizedBox.shrink(),
                      Wrap(
                        spacing: ThemeCustom.spaceHorizontal,
                        runSpacing: ThemeCustom.spaceVertical,
                        children: [
                          if (notFinished || !isFinished) thingPropertyChip(context, icon: Icons.timer_rounded, text: getDurationText(context, thing.durationMin, thing.durationMax)),
                          if (notFinished && !isFinished)
                            thingPropertyChip(context, icon: thing.priority < 0.3 ? Icons.local_cafe_rounded : Icons.priority_high_rounded, text: getPriorityText(context, thing.priority)),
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
}
