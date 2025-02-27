import "package:flutter/foundation.dart";
import "package:flutter/material.dart";
import "package:flutter_linkify/flutter_linkify.dart";
import "package:things/feature/completion/completion_helper.dart";
import "package:things/feature/thing/data/thing_fs.dart";
import "package:things/feature/thing/data/thing_repository.dart";
import "package:things/feature/thing/thing_property_chip.dart";
import "package:things/router/app_router.dart";
import "package:things/router/app_router.gr.dart";
import "package:things/theme/theme_custom.dart";
import "package:things/flutter_essentials/library.dart";
import "package:url_launcher/url_launcher.dart";

class ThingPreview extends StatefulWidget {
  const ThingPreview({
    required super.key,
    required this.thingId,
    this.onTap,
    this.lightweight = false,
    this.highlighted = true,
  });

  final String thingId;
  final Function()? onTap;
  final bool lightweight;
  final bool highlighted;

  @override
  State<ThingPreview> createState() => _ThingPreviewState();
}

class _ThingPreviewState extends State<ThingPreview> {
  late final ValueListenable<ThingFS?> _thingListenable;

  @override
  void initState() {
    super.initState();
    _thingListenable = ThingRepository().dataNotifiersOf([widget.thingId]).first;
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThingFS?>(
      valueListenable: _thingListenable,
      builder: (context, thing, _) {
        if (thing == null) {
          return kDebugMode ? const Text("TODO: Loading...") : const Center(child: CircularProgressIndicator());
        }

        final bool finished = thing.temporallyOrFullyFinished();
        final bool blocked = thing.blocked();

        return Hero(
          tag: "thing-${thing.id ?? thing.creationId}",
          child: FilledCard(
            onTap: widget.onTap ?? () => AppRouter().navigate(ThingRoute(thingId: thing.id ?? thing.creationId, groupId: thing.groupId)),
            color: _getCardColor(context, finished),
            textColor: widget.highlighted ? null : ThemeCustom.colorScheme(context).onSurface,
            outlined: !widget.highlighted,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!widget.lightweight) _buildPropertyChips(context, thing, finished, blocked),
                const Gap.verticalNewSection(),
                _buildTitleText(context, thing),
                const Gap.vertical(),
                if (thing.description != null) _buildDescriptionText(context, thing),
                const Gap.vertical(),
              ],
            ),
          ),
        );
      },
    );
  }

  Color? _getCardColor(BuildContext context, bool finished) {
    if (!widget.highlighted) {
      return ThemeCustom.colorScheme(context).surface;
    }

    if (finished) {
      return ThemeCustom.colorScheme(context).tertiaryContainer.withOpacity(0.5);
    }

    return null;
  }

  Widget _buildPropertyChips(BuildContext context, ThingFS thing, bool finished, bool blocked) {
    final List<Widget> thingPropertiesWrapElements = [
      if (blocked && !finished) ThingPropertyChip.blocked(context: context),
      ThingPropertyChip.completionStatus(context: context, status: getCompletionStatus(thing)),
      if (thing.deadline != null && !finished) ThingPropertyChip.deadline(deadline: thing.deadline!),
      Wrap(
        spacing: ThemeCustom.spaceHorizontal,
        runSpacing: ThemeCustom.spaceVertical,
        children: [
          if (!finished) ThingPropertyChip.duration(durationMin: thing.durationMin, durationMax: thing.durationMax, context: context),
          if (!finished) ThingPropertyChip.importance(importance: thing.importance, context: context),
        ],
      ),
    ];

    return SizedBox(
      width: double.infinity,
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        runAlignment: WrapAlignment.spaceBetween,
        spacing: ThemeCustom.spaceHorizontal,
        runSpacing: ThemeCustom.spaceVertical,
        children: thingPropertiesWrapElements,
      ),
    );
  }

  Widget _buildTitleText(BuildContext context, ThingFS thing) {
    return Linkify(
      text: thing.name?.capitalizeFirstLetter() ?? "",
      style: ThemeCustom.textTheme(context).headlineSmall!.copyWith(
            decoration: thing.deleted() ? TextDecoration.lineThrough : null,
          ),
      linkStyle: ThemeCustom.textTheme(context).headlineSmall!.copyWith(
            color: ThemeCustom.colorScheme(context).tertiary,
          ),
      onOpen: (link) async => launchUrl(Uri.parse(link.url)),
      options: const LinkifyOptions(removeWww: true),
      useMouseRegion: true,
    );
  }

  Widget _buildDescriptionText(BuildContext context, ThingFS thing) {
    return Linkify(
      text: thing.description!.capitalizeFirstLetter()!,
      style: ThemeCustom.textTheme(context).bodyMedium!.copyWith(
            decoration: thing.deleted() ? TextDecoration.lineThrough : null,
          ),
      linkStyle: ThemeCustom.textTheme(context).bodyMedium!.copyWith(
            color: ThemeCustom.colorScheme(context).tertiary,
          ),
      onOpen: (link) async => launchUrl(Uri.parse(link.url)),
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      options: const LinkifyOptions(removeWww: true),
    );
  }
}
