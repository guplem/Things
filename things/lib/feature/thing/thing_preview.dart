import "package:flutter/foundation.dart";
import "package:flutter/material.dart";
import "package:flutter_linkify/flutter_linkify.dart";
import "package:things/feature/completion/completion_helper.dart";
import "package:things/feature/thing/data/thing_fs.dart";
import "package:things/feature/thing/data/thing_repository.dart";
import "package:things/feature/thing/thing_property_chip.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/router/app_router.dart";
import "package:things/router/app_router.gr.dart";
import "package:things/theme/theme_custom.dart";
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
  });

  final String thingId;
  final Function()? onTap;

  @override
  State<ThingPreview> createState() => _ThingPreviewState();
}

class _ThingPreviewState extends State<ThingPreview> {
  late final ValueListenable<ThingFS?> _thingListenable;

  // Cached rendering properties to avoid expensive recalculations
  ThingFS? _cachedThing;
  bool? _cachedIsFinished;
  bool? _cachedIsBlocked;

  List<Widget>? _cachedPropertyChips;
  ValueNotifier<bool> lightweightMode = ValueNotifier(true);

  @override
  void initState() {
    super.initState();
    _thingListenable = ThingRepository().get([widget.thingId]).first;
  }

  @override
  void dispose() {
    // Clear cached widgets to prevent memory leaks
    _cachedPropertyChips = null;
    _cachedThing = null;
    super.dispose();
  }

  /// Updates all cached values only when the Thing data has changed.
  ///
  /// This is a performance optimization to avoid recalculating expensive
  /// properties on every build cycle. We check if the reference has changed
  /// or if the content of the Thing has changed before recalculating.
  void _updateCachedValues(ThingFS newThing, bool newLightweightMode, BuildContext context) {
    // Only recalculate if thing changed or the lightweight mode changed
    // Using != for object comparison works because ThingFS should implement proper equality
    if (_cachedThing != newThing || newLightweightMode != lightweightMode.value) {
      // Calculate all properties if in lightweight mode
      // _lightWithProperty = calculateProperty();
      // Note: So far none of the properties are calculated in lightweight mode

      // Only calculate expensive properties if not in lightweight mode
      if (!lightweightMode.value) {
        _cachedIsFinished = newThing.temporallyOrFullyFinished();
        _cachedIsBlocked = newThing.blocked();
      }

      _cachedPropertyChips = _buildPropertyChipsEfficiently(context);

      _cachedThing = newThing;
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

        _updateCachedValues(thing, lightweightMode.value, context);

        return FilledCard(
          onTap: () {
            if (lightweightMode.value) {
              setLightweight(false);
            } else {
              if (widget.onTap != null) widget.onTap!();

              if (thing.id != null) {
                AppRouter().navigate(ThingRoute(thingId: thing.id!, groupId: thing.groupId));
              } else {
                Debug.logWarning("ThingPreview: Thing ID is null");
              }
            }
          },
          textColor: ThemeCustom.colorScheme(context).onSurface,
          outlined: true,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Only show property chips in full mode and if they've been calculated
              ValueListenableBuilder(
                valueListenable: lightweightMode,
                builder: (context, bool isLightweight, _) {
                  if (!isLightweight && _cachedPropertyChips != null) {
                    return SizedBox(
                      width: double.infinity,
                      child: Row(
                        children: [
                          Expanded(
                            child: Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              runAlignment: WrapAlignment.spaceBetween,
                              spacing: ThemeCustom.spaceHorizontal,
                              runSpacing: ThemeCustom.spaceVertical,
                              children: _cachedPropertyChips!,
                            ),
                          ),
                          IconButton(onPressed: () => setLightweight(true), icon: const Icon(Icons.expand_less)),
                        ],
                      ),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
              const Gap.verticalNewSection(),
              _buildTitleText(context, thing),
              const Gap.vertical(),
              if (thing.description != null) _buildDescriptionText(context, thing),
              const Gap.vertical(),
            ],
          ),
        );
      },
    );
  }

  /// Efficiently builds property chips with minimal widget creation.
  ///
  /// Creates only the necessary widgets based on the thing's properties
  /// and current state. This improves performance by reducing the widget
  /// tree complexity.
  List<Widget> _buildPropertyChipsEfficiently(BuildContext context) {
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

  void setLightweight(bool bool) {
    if (_cachedThing == null) return;

    _updateCachedValues(_cachedThing!, bool, context);

    if (bool) {
      // Is lightweight
    } else {
      // Is not lightweight
      _cachedPropertyChips = _buildPropertyChipsEfficiently(context);
    }

    lightweightMode.value = bool;
  }
}
