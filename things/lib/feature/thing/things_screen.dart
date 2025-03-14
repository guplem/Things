import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "package:things/feature/thing/data/thing_fs.dart";
import "package:things/feature/thing/data/thing_repository.dart";
import "package:things/feature/thing/thing_preview.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/feature/prioritization_algorithm.dart";

@RoutePage()
class ThingsScreen extends StatefulWidget {
  final Duration? durationMin, durationMax;
  final double? importanceMin, importanceMax;
  final bool includeIfCompletedForNow, includeIfCanNotBeDoneRightNow;

  const ThingsScreen({super.key, this.durationMin, this.durationMax, this.importanceMin, this.importanceMax, this.includeIfCompletedForNow = true, this.includeIfCanNotBeDoneRightNow = true});

  @override
  State<ThingsScreen> createState() => _ThingsScreenState();
}

class _ThingsScreenState extends State<ThingsScreen> with AutomaticKeepAliveClientMixin {
  // Keep this widget alive when it's not visible (for better scrolling)
  @override
  bool get wantKeepAlive => true;

  /// Number of items to load per pagination page
  static const int _itemsPerPage = 15;

  /// Cache of rendered ThingPreview widgets to avoid unnecessary rebuilds
  final Map<String, Widget> _widgetCache = {};

  /// All things that match current filters
  late List<ThingFS> _filteredThings = [];

  /// IDs of things currently visible in the UI
  List<String> _visibleThingIds = [];

  /// Current pagination state
  int _currentPage = 0;
  bool _isLoading = false;
  bool _isInitialized = false;

  /// Scroll controller for pagination
  late ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);

    // Initialize the list after the first frame renders
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshList();
    });
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _widgetCache.clear();
    super.dispose();
  }

  @override
  void didUpdateWidget(ThingsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Refresh list if filter criteria changed
    if (_hasFilterCriteriaChanged(oldWidget)) {
      _refreshList();
    }
  }

  /// Determines if any filtering criteria changed that would require refreshing the list
  bool _hasFilterCriteriaChanged(ThingsScreen oldWidget) {
    return oldWidget.durationMin != widget.durationMin ||
        oldWidget.durationMax != widget.durationMax ||
        oldWidget.importanceMin != widget.importanceMin ||
        oldWidget.importanceMax != widget.importanceMax ||
        oldWidget.includeIfCompletedForNow != widget.includeIfCompletedForNow ||
        oldWidget.includeIfCanNotBeDoneRightNow != widget.includeIfCanNotBeDoneRightNow;
  }

  /// Refreshes the list with current filter settings and resets pagination
  void _refreshList() {
    setState(() {
      _filteredThings = _applyFilters();
      _resetPagination();
      _isInitialized = true;
    });
  }

  /// Resets pagination state and loads the first page
  void _resetPagination() {
    _currentPage = 0;
    _visibleThingIds = [];
    _loadInitialItems();
  }

  /// Loads the first page of items
  void _loadInitialItems() {
    final int itemsToShow = _getItemCountForPage(0);
    _visibleThingIds = _filteredThings.take(itemsToShow).map((thing) => thing.id!).toList();
  }

  /// Calculates how many items should be shown up to the given page
  int _getItemCountForPage(int page) {
    final int itemCount = (page + 1) * _itemsPerPage;
    return itemCount > _filteredThings.length ? _filteredThings.length : itemCount;
  }

  /// Handles scroll events to implement infinite scrolling pagination
  void _onScroll() {
    if (!_scrollController.hasClients) return;

    // Load more when user approaches the end (500px buffer)
    final bool nearEnd = _scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 500;
    final bool hasMoreItems = _currentPage * _itemsPerPage < _filteredThings.length;

    if (nearEnd && !_isLoading && hasMoreItems) {
      _loadMoreItems();
    }
  }

  /// Loads the next page of items with minimal UI impact
  void _loadMoreItems() {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
    });

    // Use microtask to prevent UI lag during loading
    Future.microtask(() {
      if (!mounted) return;

      final int nextPage = _currentPage + 1;
      final int startIndex = _currentPage * _itemsPerPage;
      final int endIndex = _getItemCountForPage(nextPage);

      if (startIndex < _filteredThings.length) {
        setState(() {
          final newIds = _filteredThings.sublist(startIndex, endIndex).map((thing) => thing.id!).toList();
          _visibleThingIds.addAll(newIds);
          _currentPage = nextPage;
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
        });
      }
    });
  }

  /// Applies all active filters to the things list
  List<ThingFS> _applyFilters() {
    // Step 1: Filter by basic criteria (deletion, completion, duration, importance)
    List<ThingFS> filtered = ThingRepository().rawData.where((thing) {
      // Remove deleted things
      if (thing.deletionDate != null) return false;

      // Filter by completion status if needed
      if (widget.includeIfCompletedForNow == false && thing.temporallyOrFullyFinished()) return false;

      // Filter by duration
      if (widget.durationMin != null && thing.durationMin < widget.durationMin!) return false;
      if (widget.durationMax != null && thing.durationMax > widget.durationMax!) return false;

      // Filter by importance
      if (widget.importanceMin != null && thing.importance < widget.importanceMin!) return false;
      if (widget.importanceMax != null && thing.importance > widget.importanceMax!) return false;

      return true;
    }).toList();

    // Step 2: Apply additional availability filter if needed
    if (widget.includeIfCanNotBeDoneRightNow == false) {
      filtered = PrioritizationAlgorithm.getThingsToDo(includeOnlyThoseThatCanBeDoneAtGivenDate: true, thingsToFilter: filtered.toSet()).toList();
    }

    // Step 3: Sort by importance (higher importance first)
    filtered.sort((a, b) => b.importance.compareTo(a.importance));

    return filtered;
  }

  /// Removes cached widgets for things no longer in the visible set
  void _cleanupCache(List<String> currentIds) {
    final Set<String> validIds = currentIds.toSet();
    final List<String> idsToRemove = _widgetCache.keys.where((id) => !validIds.contains(id)).toList();

    for (final id in idsToRemove) {
      _widgetCache.remove(id);
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required by AutomaticKeepAliveClientMixin

    // Remove cached widgets for things no longer in the list
    _cleanupCache(_visibleThingIds);

    return ScaffoldCustom.scrollable(
      pageTitle: localizedText(context).thing(2),
      appBar: AppBar(title: Text("${localizedText(context).thing(2)} (${_filteredThings.length})"), actions: [
        IconButton(
          onPressed: _refreshList,
          icon: const Icon(Icons.refresh_rounded),
          tooltip: localizedText(context).refresh,
        )
      ]),
      bodyBuilder: (BuildContext context, _) {
        return CustomScrollView(
          controller: _scrollController,
          cacheExtent: 1000, // Cache more items for smoother scrolling
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [_buildContent(context)],
        );
      },
    );
  }

  /// Builds either the list of things or an appropriate placeholder
  Widget _buildContent(BuildContext context) {
    // Show loading indicator during initialization
    if (!_isInitialized) {
      return const SliverToBoxAdapter(
        child: Center(child: CircularProgressIndicator()),
      );
    }

    // Show empty state when no things match the filters
    if (_filteredThings.isEmpty) {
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
          if (index == _visibleThingIds.length) {
            return _isLoading
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(16.0),
                      child: CircularProgressIndicator(),
                    ),
                  )
                : const SizedBox.shrink();
          }

          // Safety check for index
          if (index >= _visibleThingIds.length) {
            return const SizedBox.shrink();
          }

          // Get or create the cached widget for this thing
          final thingId = _visibleThingIds[index];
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
        childCount: _visibleThingIds.length + (_currentPage * _itemsPerPage < _filteredThings.length ? 1 : 0),
        // Performance optimizations
        addAutomaticKeepAlives: true,
        addRepaintBoundaries: true,
        addSemanticIndexes: false,
      ),
    );
  }
}
