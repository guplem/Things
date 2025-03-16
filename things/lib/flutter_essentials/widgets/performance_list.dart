import "package:flutter/material.dart";

/// A high-performance list widget with smart pagination, efficient caching,
/// and optimized rendering for handling large datasets.
///
/// Features:
/// - Automatic pagination with configurable page size
/// - Widget caching to prevent expensive rebuilds
/// - Memory-efficient rendering using SliverList and RepaintBoundary
/// - Handles loading states, empty states, and pagination loading
/// - Supports custom prefix widgets (headers, etc.)
class PerformanceList<T> extends StatefulWidget {
  /// All items that should be displayed in the list after pagination
  final List<T> items;

  /// Function to build a widget for each item, with caching support
  /// Should return a stable widget key for the given item for proper caching
  final Widget Function(BuildContext context, T item, int index) itemBuilder;

  /// Function to extract a unique identifier from each item for caching
  /// This ID will be used as the key in the widget cache
  final String Function(T item) itemIdExtractor;

  /// Number of items to load per pagination page
  final int itemsPerPage;

  /// Widget to display when the items list is empty
  final Widget emptyWidget;

  /// Widget to display during initial loading
  final Widget? loadingWidget;

  /// Widget to display at the bottom when loading more items
  final Widget? loadingMoreWidget;

  /// Optional scroll controller. If not provided, one will be created internally
  final ScrollController? scrollController;

  /// Optional list of widgets to display before the main list (headers, etc.)
  final List<Widget>? prefixWidgets;

  /// How far to render beyond the visible area for smoother scrolling
  final double cacheExtent;

  /// Padding at bottom of the list to allow room for FAB or other overlays
  final double? bottomPadding;

  /// Whether to shrink the list to fit its contents, for nested scrolling scenarios
  final bool shrinkWrap;

  /// Scroll physics to use, useful for nested scrolling
  final ScrollPhysics? physics;

  /// Constructor for the PerformanceList widget
  const PerformanceList({
    required this.items,
    required this.itemBuilder,
    required this.itemIdExtractor,
    required this.emptyWidget,
    this.itemsPerPage = 15,
    this.loadingWidget,
    this.loadingMoreWidget,
    this.scrollController,
    this.prefixWidgets,
    this.cacheExtent = 1000,
    this.bottomPadding,
    this.shrinkWrap = false,
    this.physics,
    super.key,
  });

  @override
  State<PerformanceList<T>> createState() => _PerformanceListState<T>();
}

class _PerformanceListState<T> extends State<PerformanceList<T>> {
  /// Internal scroll controller if none is provided
  late final ScrollController _scrollController;

  /// Cache of rendered item widgets to prevent expensive rebuilds
  /// Keys are item IDs, values are the cached widgets
  final Map<String, Widget> _widgetCache = {};

  /// Current pagination page, used to calculate which items to show
  int _currentPaginationPage = 0;

  /// Items that are currently visible in the UI (paginated subset)
  List<T> _currentlyVisibleItems = [];

  /// Flag indicating if more items are currently being loaded
  bool _isLoadingMoreItems = false;

  /// Flag indicating if the initial data load has completed
  bool _isInitialLoadComplete = false;

  /// Whether this widget owns the scroll controller
  bool _ownsScrollController = false;

  @override
  void initState() {
    super.initState();

    // Use provided scroll controller or create a new one
    if (widget.scrollController != null) {
      _scrollController = widget.scrollController!;
    } else {
      _scrollController = ScrollController();
      _ownsScrollController = true;
    }

    // Set up scroll controller listener for pagination
    _scrollController.addListener(_handleScrollForPagination);

    // Initialize the list after the first frame renders to ensure proper layout
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeListWithFirstPage();
    });
  }

  @override
  void dispose() {
    // Clean up resources
    if (_ownsScrollController) {
      _scrollController.removeListener(_handleScrollForPagination);
      _scrollController.dispose();
    } else {
      _scrollController.removeListener(_handleScrollForPagination);
    }

    _widgetCache.clear();
    super.dispose();
  }

  @override
  void didUpdateWidget(PerformanceList<T> oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Update scroll controller if it changed
    if (widget.scrollController != oldWidget.scrollController) {
      if (_ownsScrollController) {
        _scrollController.dispose();
      } else {
        _scrollController.removeListener(_handleScrollForPagination);
      }

      if (widget.scrollController != null) {
        _scrollController = widget.scrollController!;
        _ownsScrollController = false;
      } else {
        _scrollController = ScrollController();
        _ownsScrollController = true;
      }

      _scrollController.addListener(_handleScrollForPagination);
    }

    // Check if items have changed significantly and require a refresh
    if (_shouldRefreshItems(oldWidget.items, widget.items)) {
      _cleanupWidgetCache();
      _initializeListWithFirstPage();
    }
  }

  /// Determines if the items list has changed enough to warrant a refresh
  bool _shouldRefreshItems(List<T> oldItems, List<T> newItems) {
    // Simple but effective initial check: different lengths mean different content
    if (oldItems.length != newItems.length) return true;

    // For complex items, you might want more sophisticated comparison logic
    // This could include comparing IDs or timestamps of items, for example

    return false;
  }

  /// Initializes the list with the first page of data
  void _initializeListWithFirstPage() {
    setState(() {
      _currentPaginationPage = 0;
      _currentlyVisibleItems = [];

      if (widget.items.isNotEmpty) {
        final int itemCount = _calculateItemCountForPage(0);
        _currentlyVisibleItems = widget.items.take(itemCount).toList();
      }

      _isInitialLoadComplete = true;
    });
  }

  /// Calculates how many items should be shown up to the given page
  int _calculateItemCountForPage(int page) {
    int itemCount = (page + 1) * widget.itemsPerPage;
    return itemCount > widget.items.length ? widget.items.length : itemCount;
  }

  /// Monitors scroll position to implement infinite scrolling pagination
  void _handleScrollForPagination() {
    if (!_scrollController.hasClients) return;

    // Load more when user approaches the end (500px buffer for smoother experience)
    final bool isNearEndOfScroll = _scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 500;

    final bool hasMoreItemsToLoad = _currentPaginationPage * widget.itemsPerPage < widget.items.length;

    if (isNearEndOfScroll && !_isLoadingMoreItems && hasMoreItemsToLoad) {
      _loadNextPageOfItems();
    }
  }

  /// Loads the next page of items with minimal UI impact
  void _loadNextPageOfItems() {
    if (_isLoadingMoreItems) return;

    setState(() {
      _isLoadingMoreItems = true;
    });

    // Use microtask to prevent UI lag during loading operation
    Future.microtask(() {
      if (!mounted) return;

      final int nextPage = _currentPaginationPage + 1;
      final int startIndex = _currentPaginationPage * widget.itemsPerPage;
      final int endIndex = _calculateItemCountForPage(nextPage);

      if (startIndex < widget.items.length) {
        setState(() {
          // Add new items to the visible set without rebuilding existing items
          final newItems = widget.items.sublist(startIndex, endIndex);
          _currentlyVisibleItems = [..._currentlyVisibleItems, ...newItems];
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

  /// Removes cached widgets no longer needed to prevent memory leaks
  void _cleanupWidgetCache() {
    if (_currentlyVisibleItems.isEmpty) {
      _widgetCache.clear();
      return;
    }

    // Get current valid IDs
    final Set<String> validIds = _currentlyVisibleItems.map((item) => widget.itemIdExtractor(item)).toSet();

    // Remove widgets that are no longer visible
    final List<String> idsToRemove = _widgetCache.keys.where((id) => !validIds.contains(id)).toList();

    for (final id in idsToRemove) {
      _widgetCache.remove(id);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Clean up any unused widgets in the cache
    _cleanupWidgetCache();

    return CustomScrollView(
      controller: _scrollController,
      cacheExtent: widget.cacheExtent,
      physics: widget.physics ?? const AlwaysScrollableScrollPhysics(),
      shrinkWrap: widget.shrinkWrap, // Use shrinkWrap parameter
      slivers: [
        // Optional prefix widgets (headers, etc.)
        if (widget.prefixWidgets != null && widget.prefixWidgets!.isNotEmpty) ...widget.prefixWidgets!.map((w) => SliverToBoxAdapter(child: w)),

        // Main content: loading indicator, empty view, or paginated list
        _buildContentSliver(),

        // Optional bottom padding
        if (widget.bottomPadding != null && widget.bottomPadding! > 0)
          SliverToBoxAdapter(
            child: SizedBox(height: widget.bottomPadding),
          ),
      ],
    );
  }

  /// Builds the main content sliver based on the current state
  Widget _buildContentSliver() {
    // Show loading indicator during initialization
    if (!_isInitialLoadComplete) {
      return SliverToBoxAdapter(
        child: Center(
          child: widget.loadingWidget ?? const CircularProgressIndicator(),
        ),
      );
    }

    // Show empty state when no items are available
    if (widget.items.isEmpty) {
      return SliverToBoxAdapter(child: widget.emptyWidget);
    }

    // Show the paginated list of items
    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          // Show loading indicator at the end when loading more items
          if (index == _currentlyVisibleItems.length) {
            return _isLoadingMoreItems
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: widget.loadingMoreWidget ?? const CircularProgressIndicator(),
                    ),
                  )
                : const SizedBox.shrink();
          }

          // Safety check for index
          if (index >= _currentlyVisibleItems.length) {
            return const SizedBox.shrink();
          }

          final item = _currentlyVisibleItems[index];
          final String itemId = widget.itemIdExtractor(item);

          // Get or create the cached widget for this item
          _widgetCache[itemId] ??= RepaintBoundary(
            child: widget.itemBuilder(context, item, index),
          );

          return _widgetCache[itemId]!;
        },
        // Include one extra item for the loading indicator when more items are available
        childCount: _currentlyVisibleItems.length + (_currentPaginationPage * widget.itemsPerPage < widget.items.length ? 1 : 0),
        // Performance optimizations
        addAutomaticKeepAlives: true,
        addRepaintBoundaries: true,
        addSemanticIndexes: false,
      ),
    );
  }
}
