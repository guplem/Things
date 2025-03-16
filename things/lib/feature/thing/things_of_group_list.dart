import "package:flutter/foundation.dart";
import "package:flutter/material.dart";
import "package:things/global/widgets/library.dart";
import "package:things/feature/group/data/group_fs.dart";
import "package:things/feature/group/data/group_repository.dart";
import "package:things/feature/thing/data/thing_repository.dart";
import "package:things/feature/thing/data/thing_fs.dart";
import "package:things/feature/user/user_members_editor.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/feature/thing/thing_preview.dart";
import "package:things/router/app_router.dart";
import "package:things/router/app_router.gr.dart";
import "package:things/theme/theme_custom.dart";

/// A scrollable list of Things belonging to a Group with pagination support.
///
/// Optimized for performance with:
/// - Efficient widget caching through a cache map
/// - Smart pagination that loads items only when needed
/// - Memory-efficient rendering using SliverList and RepaintBoundary
/// - Minimal rebuilds with careful state management
class ThingsOfGroupList extends StatefulWidget {
  /// The unique identifier of the group whose things should be displayed
  final String groupId;

  /// Controller for the scrollable list, used for pagination and position tracking
  final ScrollController scrollController;

  const ThingsOfGroupList({super.key, required this.groupId, required this.scrollController});

  @override
  State<ThingsOfGroupList> createState() => _ThingsOfGroupListState();
}

class _ThingsOfGroupListState extends State<ThingsOfGroupList> with AutomaticKeepAliveClientMixin {
  // Keep this widget alive when it's not visible (for better UX when navigating back)
  @override
  bool get wantKeepAlive => true;

  /// Data source for things belonging to the specified group
  late final ValueListenable<List<ValueNotifier<ThingFS>>> _thingsNotifier;

  /// Data source for the group's information
  late final ValueListenable<GroupFS?> _groupNotifier;

  /// Number of items to load per pagination page (performance optimization)
  static const int _itemsPerPage = 15;

  /// Cache of rendered ThingPreview widgets to prevent expensive rebuilds
  /// Keys are thing IDs, values are the cached widgets
  final Map<String, Widget> _widgetCache = {};

  /// Current pagination page, used to calculate which items to show
  int _currentPaginationPage = 0;

  /// All thing IDs available from the data source, in their original order
  List<String> _allAvailableThingIds = [];

  /// Thing IDs that are currently visible in the UI (paginated subset)
  List<String> _currentlyVisibleThingIds = [];

  /// Flag indicating if more items are currently being loaded
  bool _isLoadingMoreItems = false;

  /// Flag indicating if the initial data load has completed
  bool _isInitialLoadComplete = false;

  @override
  void initState() {
    super.initState();
    // Initialize data sources
    _thingsNotifier = ThingRepository().getThingsOfGroup(widget.groupId);
    _groupNotifier = GroupRepository().get([widget.groupId]).first;

    // Set up scroll controller listener for pagination
    widget.scrollController.addListener(_handleScrollForPagination);

    // Initialize the list after the first frame renders to ensure proper layout
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeListWithFirstPage();
    });
  }

  @override
  void dispose() {
    // Clean up resources
    widget.scrollController.removeListener(_handleScrollForPagination);
    _widgetCache.clear();
    super.dispose();
  }

  /// Initializes the list with the first batch of data
  void _initializeListWithFirstPage() {
    final thingsList = _thingsNotifier.value;
    if (thingsList.isNotEmpty && !_isInitialLoadComplete) {
      setState(() {
        _allAvailableThingIds = thingsList.map((thing) => thing.value.id!).toList();
        _loadInitialPageOfItems();
        _isInitialLoadComplete = true;
      });
    }
  }

  /// Loads the first page of items and resets pagination state
  void _loadInitialPageOfItems() {
    _currentPaginationPage = 0;
    _currentlyVisibleThingIds = [];

    final int itemCount = _calculateItemCountForPage(0);
    _currentlyVisibleThingIds = _allAvailableThingIds.sublist(0, itemCount);
  }

  /// Calculates how many items should be shown up to the given page
  /// Returns the smaller of (itemsPerPage * (page+1)) and the total items available
  int _calculateItemCountForPage(int page) {
    int itemCount = (page + 1) * _itemsPerPage;
    return itemCount > _allAvailableThingIds.length ? _allAvailableThingIds.length : itemCount;
  }

  /// Monitors scroll position to implement infinite scrolling pagination
  /// Loads more items when user approaches the end of the current content
  void _handleScrollForPagination() {
    if (!widget.scrollController.hasClients) return;

    // Load more when user approaches the end (500px buffer for smoother experience)
    final bool isNearEndOfScroll = widget.scrollController.position.pixels >= widget.scrollController.position.maxScrollExtent - 500;

    final bool hasMoreItemsToLoad = _currentPaginationPage * _itemsPerPage < _allAvailableThingIds.length;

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

      if (startIndex < _allAvailableThingIds.length) {
        setState(() {
          // Add new IDs to the visible set without rebuilding existing items
          _currentlyVisibleThingIds.addAll(_allAvailableThingIds.sublist(startIndex, endIndex));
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

  /// Updates the list when data source changes
  ///
  /// This method is called after the build phase to handle updates
  /// from the ValueListenable without causing rebuild during build
  void _updateListFromDataSource(List<ValueNotifier<ThingFS>> updatedThingsList) {
    if (!_isInitialLoadComplete || _hasListContentChanged(updatedThingsList)) {
      // Extract IDs from the updated list
      final List<String> newThingIds = updatedThingsList.map((thing) => thing.value.id!).toList();

      // Clean up widget cache for removed items to prevent memory leaks
      _removeUnusedWidgetsFromCache(newThingIds);

      // Update list state
      setState(() {
        _allAvailableThingIds = newThingIds;

        // Reset pagination if significant changes detected
        if (_shouldResetPaginationState(newThingIds)) {
          _loadInitialPageOfItems();
          _isInitialLoadComplete = true;
        } else if (_currentlyVisibleThingIds.isNotEmpty) {
          // Keep only valid IDs in the visible list
          _currentlyVisibleThingIds = _currentlyVisibleThingIds.where((id) => _allAvailableThingIds.contains(id)).toList();
        }
      });
    }
  }

  /// Determines if the list needs a refresh based on changes in data
  bool _hasListContentChanged(List<ValueNotifier<ThingFS>> thingsList) {
    // Check if the length changed (simple but effective for most cases)
    if (_allAvailableThingIds.length != thingsList.length) return true;

    // In a more complex scenario, we could check content changes too
    return false;
  }

  /// Determines if pagination should be reset based on significant list changes
  bool _shouldResetPaginationState(List<String> newIds) {
    return !_isInitialLoadComplete ||
        _currentlyVisibleThingIds.isEmpty ||
        (newIds.length < _currentlyVisibleThingIds.length) ||
        // Reset if more than 50% of visible items are no longer valid
        _currentlyVisibleThingIds.where((id) => !newIds.contains(id)).length > _currentlyVisibleThingIds.length / 2;
  }

  /// Removes cached widgets for things no longer in the list to prevent memory leaks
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

    return ValueListenableBuilder<List<ValueNotifier<ThingFS>>>(
      valueListenable: _thingsNotifier,
      builder: (context, thingsList, _) {
        // Process list updates after the build phase completes
        // to avoid rebuild during build errors
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            _updateListFromDataSource(thingsList);
          }
        });

        return CustomScrollView(
          controller: widget.scrollController,
          cacheExtent: 1000, // Cache more items for smoother scrolling
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // Group Header
            SliverToBoxAdapter(
              child: _buildGroupHeaderSection(context),
            ),

            // Things List or Empty State
            _buildThingsListSection(),
          ],
        );
      },
    );
  }

  /// Builds the group header section with group information and actions
  Widget _buildGroupHeaderSection(BuildContext context) {
    return SmartPaddingCenterColumn(
      child: Padding(
        padding: const EdgeInsets.only(top: ThemeCustom.spaceVertical),
        child: ValueListenableBuilder<GroupFS?>(
          valueListenable: _groupNotifier,
          builder: (context, group, _) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    UserMembersEditor(initialValue: group?.members, showEditButton: false, onUpdate: (_) {}),
                    TitleSection(group?.nameFormatted ?? localizedText(context).thing(2)),
                    const Gap.horizontal(),
                    IconButton(
                      tooltip: localizedText(context).edit,
                      icon: const Icon(Icons.edit_rounded),
                      onPressed: () => AppRouter().navigate(GroupRoute(groupId: widget.groupId)),
                    ),
                  ],
                ),
                const Gap.vertical(),
                Text(
                  " ${_thingsNotifier.value.length} ${localizedText(context).thing(_thingsNotifier.value.length)}",
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const Gap.vertical(),
              ],
            );
          },
        ),
      ),
    );
  }

  /// Builds either the list of things or an appropriate placeholder
  /// based on current data state (loading, empty, or populated)
  Widget _buildThingsListSection() {
    // Show loading indicator during initialization
    if (!_isInitialLoadComplete) {
      return const SliverToBoxAdapter(
        child: Center(child: CircularProgressIndicator()),
      );
    }

    // Show empty state when no things are available
    if (_allAvailableThingIds.isEmpty) {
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
        childCount: _currentlyVisibleThingIds.length + (_currentPaginationPage * _itemsPerPage < _allAvailableThingIds.length ? 1 : 0),
        // Performance optimizations
        addAutomaticKeepAlives: true,
        addRepaintBoundaries: true,
        addSemanticIndexes: false,
      ),
    );
  }
}
