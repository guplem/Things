import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "package:flutter_linkify/flutter_linkify.dart";
import "package:intl/intl.dart";
import "package:things/feature/dependency/model/dependency_fs.dart";
import "package:things/feature/duration/duration_helper.dart";
import "package:things/feature/importance/importance_helper.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/feature/thing/thing_property_chip.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/router/app_router.gr.dart";
import "package:things/theme/theme_custom.dart";
import "package:things/flutter_essentials/library.dart";
import "package:url_launcher/url_launcher.dart";

class ThingPreview extends StatefulWidget {
  const ThingPreview({required this.thing, this.bidirectionalDependencies, required Key? key, this.onTap, this.lightweight = false, this.highlighted = true}) : super(key: key);

  final ThingFS thing;
  final Set<DependencyFS>? bidirectionalDependencies;
  final Function()? onTap;
  final bool lightweight;
  final bool highlighted;

  @override
  State<ThingPreview> createState() => _ThingPreviewState();
}

class _ThingPreviewState extends State<ThingPreview> {
  // This is done so this calculations do not have to be done on every frame, improving the performance
  late final bool finished;
  late final bool blocked;
  late final int statusCompletion;
  late final IconData statusCompletionIcon;
  late final List<Widget>? thingPropertiesWrapElements;
  bool wrapElementsInitialized = false;

  @override
  void initState() {
    super.initState();
    finished = widget.thing.temporallyOrFullyFinished();
    blocked = widget.thing.blocked();
    statusCompletion = getCompletionStatus(widget.thing);
    statusCompletionIcon = getCompletionStatusIcon(statusCompletion);
  }

  @override
  Widget build(BuildContext context) {
    final String statusCompletionText = getCompletionStatusText(context, statusCompletion);
    final String statusCompletionTooltip = getCompletionStatusTooltip(context, statusCompletion);

    if (!wrapElementsInitialized) {
      thingPropertiesWrapElements = [
        if (blocked && !finished) ThingPropertyChip(icon: Icons.hourglass_top_rounded, text: localizedText(context).blocked, tooltip: null),
        ThingPropertyChip(icon: statusCompletionIcon, text: statusCompletionText, tooltip: statusCompletionTooltip),
        if (widget.thing.deadline != null && !finished) ThingPropertyChip(icon: Icons.calendar_month_rounded, text: DateFormat.yMMMMd().add_Hm().format(widget.thing.deadline!)),
        Wrap(
          spacing: ThemeCustom.spaceHorizontal,
          runSpacing: ThemeCustom.spaceVertical,
          children: [
            if (!finished)
              ThingPropertyChip(
                icon: Icons.timer_rounded,
                text: getDurationText(context, widget.thing.durationMin, widget.thing.durationMax),
              ),
            if (!finished)
              ThingPropertyChip(
                icon: getImportanceIcon(context, widget.thing.importance),
                text: getImportanceLabel(context, widget.thing.importance) + (!isExpectedImportanceValue(widget.thing.importance) ? " (${widget.thing.importance})" : ""),
                color: isExpectedImportanceValue(widget.thing.importance) ? null : ThemeCustom.colorScheme(context).errorContainer,
              ),
          ],
        ),
      ];

      WidgetsBinding.instance.addPostFrameCallback((_) {
        setState(() => wrapElementsInitialized = true);
      });
    }

    return Hero(
      tag: "thing-${widget.thing.id ?? widget.thing.creationId}", // creationId used just to have a unique "hero tag". If no thing.id exists, forget about "hero" animations
      child: FilledCard(
        onTap: widget.onTap != null ? () => widget.onTap!() : () => context.router.navigate(ThingRoute(thing: widget.thing, thingId: widget.thing.id ?? widget.thing.creationId, groupId: widget.thing.groupId)),
        color: widget.highlighted
            ? finished
                ? ThemeCustom.colorScheme(context).tertiaryContainer.withOpacity(0.5)
                : null
            : ThemeCustom.colorScheme(context).background,
        textColor: widget.highlighted ? null : ThemeCustom.colorScheme(context).onBackground,
        outlined: !widget.highlighted,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!widget.lightweight)
              SizedBox(
                width: double.infinity,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  runAlignment: WrapAlignment.spaceBetween,
                  spacing: ThemeCustom.spaceHorizontal,
                  runSpacing: ThemeCustom.spaceVertical,
                  children: thingPropertiesWrapElements!,
                ),
              ),
            const Gap.verticalNewSection(),
            Linkify(
              text: widget.thing.name?.capitalizeFirstLetter() ?? "",
              style: ThemeCustom.textTheme(context).headlineSmall,
              linkStyle: ThemeCustom.textTheme(context).headlineSmall!.copyWith(color: ThemeCustom.colorScheme(context).tertiary),
              onOpen: (link) async => launchUrl(Uri.parse(link.url)),
              options: const LinkifyOptions(removeWww: true),
              useMouseRegion: true,
            ),
            const Gap.vertical(),
            if (widget.thing.description != null)
              Linkify(
                text: widget.thing.description!.capitalizeFirstLetter()!,
                linkStyle: ThemeCustom.textTheme(context).bodyLarge!.copyWith(color: ThemeCustom.colorScheme(context).tertiary),
                onOpen: (link) async => launchUrl(Uri.parse(link.url)),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                options: const LinkifyOptions(removeWww: true),
              ),
            const Gap.vertical(),
          ],
        ),
      ),
    );
  }

  int getCompletionStatus(ThingFS thing) {
    if (thing.notStarted()) return 0;
    if (thing.ongoing()) return 1;
    if (thing.temporallyFinished()) return 2;
    if (thing.fullyFinished()) return 3;
    return -1;
  }

  IconData getCompletionStatusIcon(int status) {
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

  String getCompletionStatusText(BuildContext context, int status) {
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

  String getCompletionStatusTooltip(BuildContext context, int status) {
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
