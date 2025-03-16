import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "package:things/feature/thing/data/thing_fs.dart";
import "package:things/feature/thing/data/thing_repository.dart";
import "package:things/feature/thing/thing_preview.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/feature/prioritization_algorithm.dart";

/// Screen displaying a filterable list of Things with pagination support.
///
/// Uses the PerformanceList widget which provides:
/// - Efficient widget caching
/// - Smart pagination
/// - Memory-efficient rendering
/// - Minimal rebuilds
@RoutePage()
class ThingsScreen extends StatefulWidget {
  /// Minimum duration filter for things to display
  final Duration? durationMin;

  /// Maximum duration filter for things to display
  final Duration? durationMax;

  /// Minimum importance filter for things to display
  final double? importanceMin;

  /// Maximum importance filter for things to display
  final double? importanceMax;

  /// Whether to include things that are completed for now
  final bool includeIfCompletedForNow;

  /// Whether to include things that cannot be done right now
  final bool includeIfCanNotBeDoneRightNow;

  const ThingsScreen({super.key, this.durationMin, this.durationMax, this.importanceMin, this.importanceMax, this.includeIfCompletedForNow = true, this.includeIfCanNotBeDoneRightNow = true});

  @override
  State<ThingsScreen> createState() => _ThingsScreenState();
}

class _ThingsScreenState extends State<ThingsScreen> with AutomaticKeepAliveClientMixin {
  // Keep this widget alive when it's not visible (for better UX when navigating back)
  @override
  bool get wantKeepAlive => true;

  /// All things that match current filter criteria, sorted by importance
  List<ThingFS> _filteredAvailableThings = [];

  /// Controller for the main scroll view, used for pagination
  late ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();

    // Apply initial filters
    _refreshListWithCurrentFilters();
  }

  @override
  void dispose() {
    // Clean up resources
    _scrollController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(ThingsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Refresh list if filter criteria changed to show updated results
    if (_haveFilterCriteriaChanged(oldWidget)) {
      _refreshListWithCurrentFilters();
    }
  }

  /// Determines if any filtering criteria changed that would require refreshing the list
  bool _haveFilterCriteriaChanged(ThingsScreen oldWidget) {
    return oldWidget.durationMin != widget.durationMin ||
        oldWidget.durationMax != widget.durationMax ||
        oldWidget.importanceMin != widget.importanceMin ||
        oldWidget.importanceMax != widget.importanceMax ||
        oldWidget.includeIfCompletedForNow != widget.includeIfCompletedForNow ||
        oldWidget.includeIfCanNotBeDoneRightNow != widget.includeIfCanNotBeDoneRightNow;
  }

  /// Refreshes the list with current filter settings
  void _refreshListWithCurrentFilters() {
    setState(() {
      _filteredAvailableThings = _applyAllFiltersToThings();
    });
  }

  /// Applies all active filters to the things list and returns the filtered result
  /// Filtering happens in multiple stages for clarity and maintainability
  List<ThingFS> _applyAllFiltersToThings() {
    // Step 1: Filter by basic criteria (deletion, completion, duration, importance)
    List<ThingFS> filteredThings = ThingRepository().rawData.where((thing) {
      // Skip deleted things
      if (thing.deletionDate != null) return false;

      // Filter by completion status if configured
      if (widget.includeIfCompletedForNow == false && thing.temporallyOrFullyFinished()) return false;

      // Filter by duration constraints
      if (widget.durationMin != null && thing.durationMin < widget.durationMin!) return false;
      if (widget.durationMax != null && thing.durationMax > widget.durationMax!) return false;

      // Filter by importance constraints
      if (widget.importanceMin != null && thing.importance < widget.importanceMin!) return false;
      if (widget.importanceMax != null && thing.importance > widget.importanceMax!) return false;

      return true;
    }).toList();

    // Step 2: Apply additional availability filter if configured
    if (widget.includeIfCanNotBeDoneRightNow == false) {
      filteredThings = PrioritizationAlgorithm.getThingsToDo(includeOnlyThoseThatCanBeDoneAtGivenDate: true, thingsToFilter: filteredThings.toSet()).toList();
    }

    // Step 3: Sort by importance (higher importance first) for better user experience
    filteredThings.sort((a, b) => b.importance.compareTo(a.importance));

    return filteredThings;
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required by AutomaticKeepAliveClientMixin

    return ScaffoldCustom.scrollable(
      pageTitle: localizedText(context).thing(2),
      appBar: AppBar(title: Text("${localizedText(context).thing(2)} (${_filteredAvailableThings.length})"), actions: [
        IconButton(
          onPressed: _refreshListWithCurrentFilters,
          icon: const Icon(Icons.refresh_rounded),
          tooltip: localizedText(context).refresh,
        )
      ]),
      bodyBuilder: (BuildContext context, _) {
        return PerformanceList<ThingFS>(
          scrollController: _scrollController,
          items: _filteredAvailableThings,
          itemIdExtractor: (thing) => thing.id!,
          emptyWidget: SmartPaddingCenterColumn(
            child: Text(localizedText(context).noSomethingHaveBeenCreated(localizedText(context).thing(2))),
          ),
          itemBuilder: (context, thing, _) {
            return SmartPaddingCenterColumn(
              child: ThingPreview(
                key: ValueKey(thing.id),
                thingId: thing.id!,
              ),
            );
          },
        );
      },
    );
  }
}
