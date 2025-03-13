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

/// Widget that displays a preview of a Thing.
///
/// Performance optimized with memoization techniques to avoid recalculating
/// expensive properties on every build cycle. Uses cached values for:
/// - Completion state (finished/blocked)
/// - Card colors
/// - Property chip widgets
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

  /// When true, reduces the content displayed (no property chips)
  final bool lightweight;

  /// Controls if the card should be highlighted with special colors
  final bool highlighted;

  @override
  State<ThingPreview> createState() => _ThingPreviewState();
}

class _ThingPreviewState extends State<ThingPreview> {
  late final ValueListenable<ThingFS?> _thingListenable;

  // Cached rendering properties to avoid expensive recalculations
  ThingFS? _cachedThingReference;
  bool? _cachedIsFinished;
  bool? _cachedIsBlocked;
  Color? _cachedCardColor;
  List<Widget>? _cachedPropertyChips;

  @override
  void initState() {
    super.initState();
    _thingListenable = ThingRepository().get([widget.thingId]).first;
  }

  @override
  void dispose() {
    // Clear cached widgets to prevent memory leaks
    _cachedPropertyChips = null;
    _cachedThingReference = null;
    super.dispose();
  }

  /// Updates all cached values only when the Thing data has changed.
  ///
  /// This is a performance optimization to avoid recalculating expensive
  /// properties on every build cycle. We check if the reference has changed
  /// or if the content of the Thing has changed before recalculating.
  void _updateCachedValues(ThingFS thing, BuildContext context) {
    // Only recalculate if thing reference changed or content changed
    // Using != for object comparison works because ThingFS should implement proper equality
    if (_cachedThingReference != thing) {
      // Calculate expensive states only once
      _cachedIsFinished = thing.temporallyOrFullyFinished();
      _cachedIsBlocked = thing.blocked();
      _cachedCardColor = _calculateCardColor(context, _cachedIsFinished!);

      // Only build property chips if needed (not in lightweight mode)
      if (!widget.lightweight) {
        _cachedPropertyChips = _buildPropertyChipsEfficiently(context, thing, _cachedIsFinished!, _cachedIsBlocked!);
      }

      _cachedThingReference = thing;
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

        // Update cached values only if the Thing has changed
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
                // Only show property chips in full mode and if they've been calculated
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

  /// Returns the appropriate card background color based on highlighting and completion status.
  Color? _calculateCardColor(BuildContext context, bool isFinished) {
    // Non-highlighted cards always use surface color
    if (!widget.highlighted) {
      return ThemeCustom.colorScheme(context).surface;
    }

    // Finished cards get a special color with reduced opacity
    if (isFinished) {
      return ThemeCustom.colorScheme(context).tertiaryContainer.withValues(alpha: 0.5);
    }

    // Default cards use null to get the default card color
    return null;
  }

  /// Efficiently builds property chips with minimal widget creation.
  ///
  /// Creates only the necessary widgets based on the thing's properties
  /// and current state. This improves performance by reducing the widget
  /// tree complexity.
  List<Widget> _buildPropertyChipsEfficiently(BuildContext context, ThingFS thing, bool isFinished, bool isBlocked) {
    final List<Widget> propertyChips = [];

    // Blocked indicator (only shown for non-finished items)
    if (isBlocked && !isFinished) {
      propertyChips.add(ThingPropertyChip.blocked(context: context));
    }

    // Completion status (always shown)
    propertyChips.add(ThingPropertyChip.completionStatus(context: context, status: getCompletionStatus(thing)));

    // Deadline chip (only for non-finished items with deadlines)
    if (thing.deadline != null && !isFinished) {
      propertyChips.add(ThingPropertyChip.deadline(deadline: thing.deadline!));
    }

    // Duration and importance chips in a nested Wrap (only for non-finished items)
    if (!isFinished) {
      final List<Widget> innerChips = [];

      // Add duration chip if available
      innerChips.add(ThingPropertyChip.duration(durationMin: thing.durationMin, durationMax: thing.durationMax, context: context));

      // Add importance chip if available
      innerChips.add(ThingPropertyChip.importance(importance: thing.importance, context: context));

      // Only add the container if we have chips to show
      if (innerChips.isNotEmpty) {
        propertyChips.add(Wrap(
          spacing: ThemeCustom.spaceHorizontal,
          runSpacing: ThemeCustom.spaceVertical,
          children: innerChips,
        ));
      }
    }

    return propertyChips;
  }

  /// Creates a container for property chips with optimal layout settings.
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

  /// Builds the title text with appropriate styling and link handling.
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

  /// Builds the description text with appropriate styling and truncation.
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
