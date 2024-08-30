import "package:flutter/material.dart";
import "package:flutter_linkify/flutter_linkify.dart";
import "package:things/feature/completion/completion_helper.dart";
import "package:things/feature/dependency/data/dependency_fs.dart";
import "package:things/feature/thing/data/thing_fs.dart";
import "package:things/feature/thing/thing_property_chip.dart";
import "package:things/router/app_router.dart";
import "package:things/router/app_router.gr.dart";
import "package:things/theme/theme_custom.dart";
import "package:things/flutter_essentials/library.dart";
import "package:url_launcher/url_launcher.dart";

class ThingPreview extends StatefulWidget {
  const ThingPreview({required this.thing, this.bidirectionalDependencies, required super.key, this.onTap, this.lightweight = false, this.highlighted = true});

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
  }

  @override
  Widget build(BuildContext context) {
    if (!wrapElementsInitialized) {
      thingPropertiesWrapElements = [
        if (blocked && !finished) ThingPropertyChip.blocked(context: context),
        // ThingPropertyChip(icon: statusCompletionIcon, text: statusCompletionText, tooltip: statusCompletionTooltip),
        ThingPropertyChip.completionStatus(context: context, status: getCompletionStatus(widget.thing)),
        if (widget.thing.deadline != null && !finished) ThingPropertyChip.deadline(deadline: widget.thing.deadline!),
        Wrap(
          spacing: ThemeCustom.spaceHorizontal,
          runSpacing: ThemeCustom.spaceVertical,
          children: [
            if (!finished) ThingPropertyChip.duration(durationMin: widget.thing.durationMin, durationMax: widget.thing.durationMax, context: context),
            if (!finished) ThingPropertyChip.importance(importance: widget.thing.importance, context: context),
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
        onTap: widget.onTap != null ? () => widget.onTap!() : () => AppRouter().navigate(ThingRoute(thing: widget.thing, thingId: widget.thing.id ?? widget.thing.creationId, groupId: widget.thing.groupId)),
        color: widget.highlighted
            ? finished
                ? ThemeCustom.colorScheme(context).tertiaryContainer.withOpacity(0.5)
                : null
            : ThemeCustom.colorScheme(context).surface,
        textColor: widget.highlighted ? null : ThemeCustom.colorScheme(context).onSurface,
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
              style: ThemeCustom.textTheme(context).headlineSmall!.copyWith(decoration: widget.thing.deleted() ? TextDecoration.lineThrough : null),
              linkStyle: ThemeCustom.textTheme(context).headlineSmall!.copyWith(color: ThemeCustom.colorScheme(context).tertiary),
              onOpen: (link) async => launchUrl(Uri.parse(link.url)),
              options: const LinkifyOptions(removeWww: true),
              useMouseRegion: true,
            ),
            const Gap.vertical(),
            if (widget.thing.description != null)
              Linkify(
                text: widget.thing.description!.capitalizeFirstLetter()!,
                style: ThemeCustom.textTheme(context).bodyMedium!.copyWith(decoration: widget.thing.deleted() ? TextDecoration.lineThrough : null),
                linkStyle: ThemeCustom.textTheme(context).bodyMedium!.copyWith(color: ThemeCustom.colorScheme(context).tertiary),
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
}
