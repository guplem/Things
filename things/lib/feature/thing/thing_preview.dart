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

  // Cached values to avoid recalculation
  bool? _cachedFinishedState;
  bool? _cachedBlockedState;
  Color? _cachedCardColor;
  List<Widget>? _cachedPropertyChips;
  ThingFS? _lastThing;

  @override
  void initState() {
    super.initState();
    _thingListenable = ThingRepository().get([widget.thingId]).first;
  }

  @override
  void dispose() {
    _cachedPropertyChips = null;
    _lastThing = null;
    super.dispose();
  }

  // Calculate expensive values only when thing changes
  void _updateCachedValues(ThingFS thing, BuildContext context) {
    // Only recalculate if thing data changed
    if (_lastThing == null || _lastThing!.id != thing.id || _lastThing!.hashCode != thing.hashCode) {
      _cachedFinishedState = thing.temporallyOrFullyFinished();
      _cachedBlockedState = thing.blocked();
      _cachedCardColor = _getCardColor(context, _cachedFinishedState!);

      if (!widget.lightweight) {
        _cachedPropertyChips = _buildPropertyChipsEfficient(context, thing, _cachedFinishedState!, _cachedBlockedState!);
      }

      _lastThing = thing;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThingFS?>(
      valueListenable: _thingListenable,
      builder: (context, thing, _) {
        if (thing == null) {
          return kDebugMode ? const Text("TODO: Loading...") : const Center(child: CircularProgressIndicator());
        }

        // Calculate expensive values only when needed
        _updateCachedValues(thing, context);

        return Hero(
          tag: "thing-${thing.id ?? thing.creationId}",
          child: FilledCard(
            onTap: widget.onTap ?? () => AppRouter().navigate(ThingRoute(thingId: thing.id ?? thing.creationId, groupId: thing.groupId)),
            color: _cachedCardColor,
            textColor: widget.highlighted ? null : ThemeCustom.colorScheme(context).onSurface,
            outlined: !widget.highlighted,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!widget.lightweight && _cachedPropertyChips != null) _buildPropertyChipsContainer(_cachedPropertyChips!),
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
      return ThemeCustom.colorScheme(context).tertiaryContainer.withValues(alpha: 0.5);
    }

    return null;
  }

  // Optimized property chips builder that returns a list of widgets
  List<Widget> _buildPropertyChipsEfficient(BuildContext context, ThingFS thing, bool finished, bool blocked) {
    final List<Widget> thingPropertiesWrapElements = [];

    if (blocked && !finished) {
      thingPropertiesWrapElements.add(ThingPropertyChip.blocked(context: context));
    }

    thingPropertiesWrapElements.add(ThingPropertyChip.completionStatus(context: context, status: getCompletionStatus(thing)));

    if (thing.deadline != null && !finished) {
      thingPropertiesWrapElements.add(ThingPropertyChip.deadline(deadline: thing.deadline!));
    }

    // Only create this Wrap if needed
    if (!finished && (thing.durationMin != null || thing.durationMax != null || thing.importance != null)) {
      final List<Widget> innerChips = [];

      if (!finished && (thing.durationMin != null || thing.durationMax != null)) {
        innerChips.add(ThingPropertyChip.duration(durationMin: thing.durationMin, durationMax: thing.durationMax, context: context));
      }

      if (!finished && thing.importance != null) {
        innerChips.add(ThingPropertyChip.importance(importance: thing.importance, context: context));
      }

      if (innerChips.isNotEmpty) {
        thingPropertiesWrapElements.add(Wrap(
          spacing: ThemeCustom.spaceHorizontal,
          runSpacing: ThemeCustom.spaceVertical,
          children: innerChips,
        ));
      }
    }

    return thingPropertiesWrapElements;
  }

  // Create a container for property chips
  Widget _buildPropertyChipsContainer(List<Widget> chips) {
    return SizedBox(
      width: double.infinity,
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        runAlignment: WrapAlignment.spaceBetween,
        spacing: ThemeCustom.spaceHorizontal,
        runSpacing: ThemeCustom.spaceVertical,
        children: chips,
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
