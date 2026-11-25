import "package:flutter/foundation.dart";
import "package:flutter/material.dart";
import "package:flutter_linkify/flutter_linkify.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/module/completion/completion_helper.dart";
import "package:things/module/thing/data/thing_fs.dart";
import "package:things/module/thing/data/thing_repository.dart";
import "package:things/module/thing/thing_property_chip.dart";
import "package:things/module/user/data/user_repository.dart";
import "package:things/router/app_router.dart";
import "package:things/router/app_router.gr.dart";
import "package:things/theme/app_icons.dart";
import "package:things/theme/theme_custom.dart";
import "package:url_launcher/url_launcher.dart";

class ThingPreview extends StatefulWidget {
  const ThingPreview({required super.key, required this.thingId, this.onTap});

  final String thingId;
  final Function()? onTap;

  @override
  State<ThingPreview> createState() => _ThingPreviewState();
}

class _ThingPreviewState extends State<ThingPreview> with SingleTickerProviderStateMixin {
  late final ValueListenable<ThingFS?> _thingListenable;

  // Animation controller for scaling content
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  static const _animationDuration = kThemeAnimationDuration;

  // Cached rendering properties to avoid expensive recalculations
  ThingFS? _cachedThing;
  Widget? _cachedTitle;
  Widget? _cachedDescription;
  bool? _cachedIsFinished;
  String? _cachedIsBlockedReson;

  List<Widget>? _cachedPropertyChips;
  ValueNotifier<bool> lightweightMode = ValueNotifier(true);

  @override
  void initState() {
    super.initState();
    _thingListenable = ThingRepository().get([widget.thingId]).first;

    // Initialize animation controller
    _animationController = AnimationController(vsync: this, duration: _animationDuration);

    _scaleAnimation = CurvedAnimation(parent: _animationController, curve: Curves.easeInOut);
  }

  @override
  void dispose() {
    // Clear cached widgets to prevent memory leaks
    _cachedPropertyChips = null;
    _cachedTitle = null;
    _cachedDescription = null;
    _cachedThing = null;
    _animationController.dispose();
    super.dispose();
  }

  void setLightweight(bool isLightweight) {
    if (_cachedThing == null) return;

    if (lightweightMode.value != isLightweight) {
      _updateCachedValues(_cachedThing!, isLightweight, context);

      if (isLightweight) {
        // Collapsing: animate out first, then update state
        _animationController.reverse().then((_) {
          if (mounted) {
            lightweightMode.value = isLightweight;
          }
        });
      } else {
        // Expanding: update state first, then animate in
        lightweightMode.value = isLightweight;
        _animationController.forward(from: 0.0);
      }
    }
  }

  /// Updates all cached values only when the Thing data or the lightweight mode changes, reducing unnecessary recalculations
  void _updateCachedValues(ThingFS newThing, bool newLightweightMode, BuildContext context) {
    // Only recalculate if thing changed or the lightweight mode changed
    if (_cachedThing != newThing || newLightweightMode != lightweightMode.value) {
      // Build lightweight widgets/data
      _cachedTitle = getTitle(newThing, newLightweightMode);
      _cachedDescription = getDescription(newThing, newLightweightMode);

      if (!newLightweightMode) {
        // Full calculations for detailed view
        _cachedIsFinished = newThing.temporallyOrFullyFinished(date: DateTime.now());
        _cachedIsBlockedReson = newThing.blockedReason(context: context);

        _cachedPropertyChips = _buildPropertyChipsEfficiently(context);
      }

      _cachedThing = newThing;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThingFS?>(
      valueListenable: _thingListenable,
      builder: (context, thing, _) {
        if (thing == null) {
          return kDebugMode ? const Text("Loading...") : const Center(child: CircularProgressIndicator());
        }

        _updateCachedValues(thing, lightweightMode.value, context);

        return FilledCard(
          onLongPress: () {
            showDialog<Set<String>>(
              context: context,
              builder: (BuildContext dialogContext) {
                return AlertDialog(
                  title: Text(localizedText(context).setAsActiveThing),
                  content: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(localizedText(context).doYouWantToSetAsActiveThing, style: ThemeCustom.textTheme(context).bodyMedium),
                        const SizedBox(height: ThemeCustom.spaceVertical),
                      ],
                    ),
                  ),
                  actions: [
                    TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(localizedText(context).cancel)),
                    FilledButton(
                      onPressed: () {
                        UserRepository().updateActiveThing(newThing: _cachedThing!, removeActiveThingIfEqualsGivenThing: false);
                        Navigator.of(context).pop();
                      },
                      child: Text(localizedText(context).yes),
                    ),
                  ],
                );
              },
            );
          },
          onTap: () {
            if (lightweightMode.value) {
              setLightweight(false);
            } else {
              if (widget.onTap != null) widget.onTap!();

              if (_cachedThing?.id != null) {
                AppRouter().navigate(ThingRoute(thingId: _cachedThing!.id!, groupId: _cachedThing!.groupId));
              } else {
                Debug.logWarning("ThingPreview: Thing ID is null");
              }
            }
          },
          textColor: ThemeCustom.colorScheme(context).onSurface,
          outlined: true,
          child: ValueListenableBuilder(
            valueListenable: lightweightMode,
            builder: (context, isLightweight, _) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Property chips with size animation to ensure smooth movement of content below
                  if (!isLightweight && _cachedPropertyChips != null && _cachedPropertyChips!.isNotEmpty)
                    SizeTransition(
                      sizeFactor: _scaleAnimation,
                      alignment: Alignment.center, // Center along the vertical axis (matches the previous axisAlignment: 0.0 behavior)
                      child: AnimatedBuilder(
                        animation: _scaleAnimation,
                        builder: (context, child) => Opacity(opacity: _scaleAnimation.value, child: child),
                        child: SizedBox(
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
                              IconButton(onPressed: () => setLightweight(true), icon: const Icon(AppIcons.collapse)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  const Gap.verticalNewSection(),
                  ?_cachedTitle,
                  const Gap.vertical(),
                  // Insert a Divider before the description if not in lightweight mode and description is present
                  if (!isLightweight && _cachedDescription != null) const Divider(),
                  ?_cachedDescription,
                  const Gap.vertical(),
                ],
              );
            },
          ),
        );
      },
    );
  }

  List<Widget> _buildPropertyChipsEfficiently(BuildContext context) {
    final List<Widget> propertyChips = [];
    if (_cachedThing == null) return propertyChips;

    // Blocked indicator (only shown for non-finished items)
    if (_cachedIsBlockedReson != null && _cachedIsFinished == false) {
      propertyChips.add(ThingPropertyChip.blocked(context: context, tooltip: _cachedIsBlockedReson!));
    }

    // Completion status (always shown)
    propertyChips.add(ThingPropertyChip.completionStatus(context: context, status: getCompletionStatus(_cachedThing!)));

    // Deadline chip (only for non-finished items with deadlines)
    if (_cachedThing!.deadline != null && _cachedIsFinished == false) {
      propertyChips.add(ThingPropertyChip.deadline(deadline: _cachedThing!.deadline!));
    }

    // Duration and importance chips in a nested Wrap (only for non-finished items)
    if (_cachedIsFinished == false) {
      final List<Widget> innerChips = [];

      // Add duration chip if available
      innerChips.add(ThingPropertyChip.duration(durationMin: _cachedThing!.durationMin, durationMax: _cachedThing!.durationMax, context: context));

      // Add importance chip if available
      innerChips.add(ThingPropertyChip.importance(importance: _cachedThing!.importance, context: context));

      // Only add the container if we have chips to show
      if (innerChips.isNotEmpty) {
        propertyChips.add(Wrap(spacing: ThemeCustom.spaceHorizontal, runSpacing: ThemeCustom.spaceVertical, children: innerChips));
      }
    }

    return propertyChips;
  }

  Widget? getTitle(ThingFS newThing, bool newLightweightMode) {
    if (newThing.name == null) return null;

    // In lightweight mode, return a simple Text widget without links
    if (newLightweightMode) {
      return Text(
        newThing.name?.capitalizeFirstLetter() ?? "",
        style: ThemeCustom.textTheme(
          context,
        ).headlineSmall!.copyWith(decoration: (newThing.deleted(date: DateTime.now())) ? TextDecoration.lineThrough : null),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      );
    }

    return Linkify(
      text: newThing.name?.capitalizeFirstLetter() ?? "",
      style: ThemeCustom.textTheme(
        context,
      ).headlineSmall!.copyWith(decoration: (newThing.deleted(date: DateTime.now())) ? TextDecoration.lineThrough : null),
      linkStyle: ThemeCustom.textTheme(context).headlineSmall!.copyWith(color: ThemeCustom.colorScheme(context).tertiary),
      onOpen: (link) async => launchUrl(Uri.parse(link.url)),
      options: const LinkifyOptions(removeWww: true),
    );
  }

  Widget? getDescription(ThingFS newThing, bool newLightweightMode) {
    if (newThing.description == null) return null;

    final TextStyle baseStyle = ThemeCustom.textTheme(
      context,
    ).bodyMedium!.copyWith(decoration: (newThing.deleted(date: DateTime.now())) ? TextDecoration.lineThrough : null);

    // In lightweight mode, return a simple Text widget without Markdown rendering for performance
    if (newLightweightMode) {
      // return Text(newThing.description?.capitalizeFirstLetter() ?? "", style: baseStyle, maxLines: 2, overflow: TextOverflow.ellipsis);
      return Linkify(
        text: newThing.description?.capitalizeFirstLetter() ?? "",
        style: ThemeCustom.textTheme(
          context,
        ).bodyMedium!.copyWith(decoration: (newThing.deleted(date: DateTime.now())) ? TextDecoration.lineThrough : null),
        linkStyle: ThemeCustom.textTheme(context).bodyMedium!.copyWith(color: ThemeCustom.colorScheme(context).tertiary),
        onOpen: (link) async => launchUrl(Uri.parse(link.url)),
        options: const LinkifyOptions(removeWww: true),
        maxLines: 2,
      );
    }

    // In full mode, render the description as Markdown
    return MarkdownBodyCustom(data: newThing.description?.capitalizeFirstLetter() ?? "", baseTextStyle: baseStyle);
  }
}
