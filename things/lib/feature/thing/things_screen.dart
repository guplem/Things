import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "package:things/feature/thing/data/thing_fs.dart";
import "package:things/feature/thing/data/thing_repository.dart";
import "package:things/feature/thing/thing_preview.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/feature/prioritization_algorithm.dart";
import "package:uuid/uuid.dart";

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

  // Pagination configuration
  static const int _pageSize = 15;

  // Cache for rendered ThingPreview widgets to prevent rebuilding
  final Map<String, Widget> _renderedThingPreviews = {};

  // State variables
  late List<ThingFS> _allFilteredThings = [];
  List<String> _visibleThingIds = [];
  int _currentPage = 0;
  bool _isLoadingMoreItems = false;
  late ScrollController _scrollController;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _scrollController.addListener(_handleScroll);

    // Initialize the list after the first frame renders
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshThingsList();
    });
  }

  @override
  void dispose() {
    _scrollController.removeListener(_handleScroll);
    _scrollController.dispose();
    _renderedThingPreviews.clear();
    super.dispose();
  }

  @override
  void didUpdateWidget(ThingsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Check if filtering criteria changed
    if (_filteringCriteriaChanged(oldWidget)) {
      _refreshThingsList();
    }
  }

  /// Check if any filtering criteria changed that would require refreshing the list
  bool _filteringCriteriaChanged(ThingsScreen oldWidget) {
    return oldWidget.durationMin != widget.durationMin ||
        oldWidget.durationMax != widget.durationMax ||
        oldWidget.importanceMin != widget.importanceMin ||
        oldWidget.importanceMax != widget.importanceMax ||
        oldWidget.includeIfCompletedForNow != widget.includeIfCompletedForNow ||
        oldWidget.includeIfCanNotBeDoneRightNow != widget.includeIfCanNotBeDoneRightNow;
  }

  /// Refresh the entire things list and reset pagination
  void _refreshThingsList() {
    setState(() {
      _allFilteredThings = _getFilteredThings();
      _resetPagination();
      _isInitialized = true;
    });
  }

  /// Reset pagination to the first page
  void _resetPagination() {
    _currentPage = 0;
    _visibleThingIds = [];
    _loadFirstPage();
  }

  /// Load the first page of things
  void _loadFirstPage() {
    final endIndex = _calculateEndIndex(0);
    _visibleThingIds = _allFilteredThings.take(endIndex).map((thing) => thing.id!).toList();
  }

  /// Calculate the end index for pagination, ensuring it's within bounds
  int _calculateEndIndex(int page) {
    int endIndex = (page + 1) * _pageSize;
    return endIndex > _allFilteredThings.length ? _allFilteredThings.length : endIndex;
  }

  /// Handle scroll events to implement pagination
  void _handleScroll() {
    if (!_scrollController.hasClients) return;

    // Load more items when approaching the end of the list (500px buffer)
    final bool nearEnd = _scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 500;
    final bool hasMoreItems = _currentPage * _pageSize < _allFilteredThings.length;

    if (nearEnd && !_isLoadingMoreItems && hasMoreItems) {
      _loadNextPage();
    }
  }

  /// Load the next page of things with minimal UI impact
  void _loadNextPage() {
    if (_isLoadingMoreItems) return;

    setState(() {
      _isLoadingMoreItems = true;
    });

    // Use microtask to prevent UI lag during loading
    Future.microtask(() {
      if (!mounted) return;

      final int nextPage = _currentPage + 1;
      final int startIndex = nextPage * _pageSize;
      final int endIndex = _calculateEndIndex(nextPage);

      if (startIndex < _allFilteredThings.length) {
        setState(() {
          final newIds = _allFilteredThings.sublist(startIndex, endIndex).map((thing) => thing.id!).toList();
          _visibleThingIds.addAll(newIds);
          _currentPage = nextPage;
          _isLoadingMoreItems = false;
        });
      } else {
        setState(() {
          _isLoadingMoreItems = false;
        });
      }
    });
  }

  /// Apply all filters to get the filtered list of things
  List<ThingFS> _getFilteredThings() {
    List<ThingFS> filtered = ThingRepository().rawData.where((thing) {
      // Remove deleted and completed Things
      if (thing.deletionDate != null) return false;
      if (widget.includeIfCompletedForNow == false && thing.temporallyOrFullyFinished()) return false;

      // Filter duration
      if (widget.durationMin != null && thing.durationMin < widget.durationMin!) return false;
      if (widget.durationMax != null && thing.durationMax > widget.durationMax!) return false;

      // Filter importance
      if (widget.importanceMin != null && thing.importance < widget.importanceMin!) return false;
      if (widget.importanceMax != null && thing.importance > widget.importanceMax!) return false;

      return true;
    }).toList();

    if (widget.includeIfCanNotBeDoneRightNow == false) {
      filtered = PrioritizationAlgorithm.getThingsToDo(includeOnlyThoseThatCanBeDoneAtGivenDate: true, thingsToFilter: filtered.toSet()).toList();
    }

    // Sort things by importance (can be extended with more sorting options)
    filtered.sort((a, b) => b.importance.compareTo(a.importance));

    return filtered;
  }

  /// Clean up the widget cache by removing IDs no longer in the visible set
  void _cleanupWidgetCache(List<String> currentIds) {
    final Set<String> validIds = currentIds.toSet();
    final List<String> idsToRemove = _renderedThingPreviews.keys.where((id) => !validIds.contains(id)).toList();

    for (final id in idsToRemove) {
      _renderedThingPreviews.remove(id);
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required by AutomaticKeepAliveClientMixin

    // Clean up widget cache when rebuilding
    _cleanupWidgetCache(_visibleThingIds);

    return ScaffoldCustom.scrollable(
      pageTitle: localizedText(context).thing(2),
      appBar: AppBar(title: Text("${localizedText(context).thing(2)} (${_allFilteredThings.length})"), actions: [
        IconButton(
          onPressed: _refreshThingsList,
          icon: const Icon(Icons.refresh_rounded),
          tooltip: localizedText(context).refresh,
        )
      ]),
      bodyBuilder: (BuildContext context, _) {
        return CustomScrollView(
          controller: _scrollController,
          cacheExtent: 1000, // Cache more items for smoother scrolling
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // Empty state or list of things
            _buildThingsList(context),
          ],
        );
      },
    );
  }

  /// Build either an empty state or the paginated list of things
  Widget _buildThingsList(BuildContext context) {
    // Show placeholder during initial loading
    if (!_isInitialized) {
      return const SliverToBoxAdapter(
        child: Center(child: CircularProgressIndicator()),
      );
    }

    // Show empty state when no things match the filters
    if (_allFilteredThings.isEmpty) {
      return SliverToBoxAdapter(
        child: SmartPaddingCenterColumn(
          child: Text(localizedText(context).noSomethingHaveBeenCreated(localizedText(context).thing(2))),
        ),
      );
    }

    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          // Loading indicator at the end
          if (index == _visibleThingIds.length) {
            return _isLoadingMoreItems
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(16.0),
                      child: CircularProgressIndicator(),
                    ),
                  )
                : const SizedBox.shrink();
          }

          // Guard against index out of range
          if (index >= _visibleThingIds.length) {
            return const SizedBox.shrink();
          }

          // Normal item display
          final thingId = _visibleThingIds[index];

          // Use cached widget if available or create and cache new one
          _renderedThingPreviews[thingId] ??= RepaintBoundary(
            child: SmartPaddingCenterColumn(
              child: ThingPreview(
                key: ValueKey(thingId),
                thingId: thingId,
              ),
            ),
          );

          return _renderedThingPreviews[thingId]!;
        },
        // +1 for the loading indicator
        childCount: _visibleThingIds.length + (_currentPage * _pageSize < _allFilteredThings.length ? 1 : 0),
        // Performance optimizations
        addAutomaticKeepAlives: true,
        addRepaintBoundaries: true,
        addSemanticIndexes: false,
      ),
    );
  }
}
