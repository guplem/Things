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
/// Optimized for performance with:
/// - Efficient widget caching through a cache map
/// - Smart pagination that loads items only when needed
/// - Memory-efficient rendering using SliverList and RepaintBoundary
/// - Filtering capabilities based on various criteria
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

  /// Number of items to load per pagination page (performance optimization)
  static const int _itemsPerPage = 15;

  /// Cache of rendered ThingPreview widgets to avoid unnecessary rebuilds
  /// Keys are thing IDs, values are the cached widgets
  final Map<String, Widget> _widgetCache = {};

  /// All things that match current filter criteria, sorted by importance
  late List<ThingFS> _filteredAvailableThings = [];

  /// Thing IDs that are currently visible in the UI (paginated subset)
  List<String> _currentlyVisibleThingIds = [];

  /// Current pagination page, used to calculate which items to show
  int _currentPaginationPage = 0;

  /// Flag indicating if more items are currently being loaded
  bool _isLoadingMoreItems = false;

  /// Flag indicating if the initial data load has completed
  bool _isInitialLoadComplete = false;

  /// Controller for the main scroll view, used for pagination
  late ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _scrollController.addListener(_handleScrollForPagination);

    // Initialize the list after the first frame renders to ensure proper layout
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshListWithCurrentFilters();
    });
  }

  @override
  void dispose() {
    // Clean up resources
    _scrollController.removeListener(_handleScrollForPagination);
    _scrollController.dispose();
    _widgetCache.clear();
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

  /// Refreshes the list with current filter settings and resets pagination
  void _refreshListWithCurrentFilters() {
    setState(() {
      _filteredAvailableThings = _applyAllFiltersToThings();
      _resetPaginationState();
      _isInitialLoadComplete = true;
    });
  }

  /// Resets pagination state and loads the first page
  void _resetPaginationState() {
    _currentPaginationPage = 0;
    _currentlyVisibleThingIds = [];
    _loadInitialPageOfItems();
  }

  /// Loads the first page of items based on current filtering
  void _loadInitialPageOfItems() {
    final int itemsToShow = _calculateItemCountForPage(0);
    _currentlyVisibleThingIds = _filteredAvailableThings.take(itemsToShow).map((thing) => thing.id!).toList();
  }

  /// Calculates how many items should be shown up to the given page
  /// Returns the smaller of (itemsPerPage * (page+1)) and the total items available
  int _calculateItemCountForPage(int page) {
    final int itemCount = (page + 1) * _itemsPerPage;
    return itemCount > _filteredAvailableThings.length ? _filteredAvailableThings.length : itemCount;
  }

  /// Monitors scroll position to implement infinite scrolling pagination
  /// Loads more items when user approaches the end of the current content
  void _handleScrollForPagination() {
    if (!_scrollController.hasClients) return;

    // Load more when user approaches the end (500px buffer for smoother experience)
    final bool isNearEndOfScroll = _scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 500;

    final bool hasMoreItemsToLoad = _currentPaginationPage * _itemsPerPage < _filteredAvailableThings.length;

    if (isNearEndOfScroll && !_isLoadingMoreItems && hasMoreItemsToLoad) {
      _loadNextPageOfItems();
    }
  }

  /// Loads the next page of items with minimal UI impact
  /// Uses microtask to avoid blocking the UI thread during loading
  void _loadNextPageOfItems() {
    if (_isLoadingMoreItems) return;

    setState(() {
      _isLoadingMoreItems = true;
    });

    // Use microtask to prevent UI lag during loading operation
    Future.microtask(() {
      if (!mounted) return;

      final int nextPage = _currentPaginationPage + 1;
      final int startIndex = _currentPaginationPage * _itemsPerPage;
      final int endIndex = _calculateItemCountForPage(nextPage);

      if (startIndex < _filteredAvailableThings.length) {
        setState(() {
          final newIds = _filteredAvailableThings.sublist(startIndex, endIndex).map((thing) => thing.id!).toList();
          _currentlyVisibleThingIds.addAll(newIds);
          _currentPaginationPage = nextPage;
          _isLoadingMoreItems = false;
        });
      } else {
        setState(() {
          _isLoadingMoreItems = false;
        });
      }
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

  /// Removes cached widgets for things no longer in the visible set to prevent memory leaks
  void _removeUnusedWidgetsFromCache(List<String> currentValidIds) {
    final Set<String> validIdSet = currentValidIds.toSet();
    final List<String> idsToRemove = _widgetCache.keys.where((id) => !validIdSet.contains(id)).toList();

    for (final id in idsToRemove) {
      _widgetCache.remove(id);
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required by AutomaticKeepAliveClientMixin

    // Remove cached widgets for things no longer in the list
    _removeUnusedWidgetsFromCache(_currentlyVisibleThingIds);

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
        return CustomScrollView(
          controller: _scrollController,
          cacheExtent: 1000, // Cache more items for smoother scrolling
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [_buildContentSection(context)],
        );
      },
    );
  }

  /// Builds either the list of things or an appropriate placeholder
  /// based on current data state (loading, empty, or populated)
  Widget _buildContentSection(BuildContext context) {
    // Show loading indicator during initialization
    if (!_isInitialLoadComplete) {
      return const SliverToBoxAdapter(
        child: Center(child: CircularProgressIndicator()),
      );
    }

    // Show empty state when no things match the filters
    if (_filteredAvailableThings.isEmpty) {
      return SliverToBoxAdapter(
        child: SmartPaddingCenterColumn(
          child: Text(localizedText(context).noSomethingHaveBeenCreated(localizedText(context).thing(2))),
        ),
      );
    }

    // Show the paginated list of things
    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          // Show loading indicator at the end when loading more items
          if (index == _currentlyVisibleThingIds.length) {
            return _isLoadingMoreItems
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(16.0),
                      child: CircularProgressIndicator(),
                    ),
                  )
                : const SizedBox.shrink();
          }

          // Safety check for index
          if (index >= _currentlyVisibleThingIds.length) {
            return const SizedBox.shrink();
          }

          // Get or create the cached widget for this thing
          final thingId = _currentlyVisibleThingIds[index];
          _widgetCache[thingId] ??= RepaintBoundary(
            child: SmartPaddingCenterColumn(
              child: ThingPreview(
                key: ValueKey(thingId),
                thingId: thingId,
              ),
            ),
          );

          return _widgetCache[thingId]!;
        },
        // Include one extra item for the loading indicator when more items are available
        childCount: _currentlyVisibleThingIds.length + (_currentPaginationPage * _itemsPerPage < _filteredAvailableThings.length ? 1 : 0),
        // Performance optimizations
        addAutomaticKeepAlives: true,
        addRepaintBoundaries: true,
        addSemanticIndexes: false,
      ),
    );
  }
}
