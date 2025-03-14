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
/// - Efficient widget caching
/// - Smart pagination
/// - Memory-efficient rendering of large lists
/// - Minimal rebuilds
class ThingsOfGroupList extends StatefulWidget {
  final String groupId;
  final ScrollController scrollController;

  const ThingsOfGroupList({super.key, required this.groupId, required this.scrollController});

  @override
  State<ThingsOfGroupList> createState() => _ThingsOfGroupListState();
}

class _ThingsOfGroupListState extends State<ThingsOfGroupList> with AutomaticKeepAliveClientMixin {
  // Keep this widget alive when it's not visible (for better scrolling)
  @override
  bool get wantKeepAlive => true;

  /// Data sources
  late final ValueListenable<List<ValueNotifier<ThingFS>>> _thingsNotifier;
  late final ValueListenable<GroupFS?> _groupNotifier;

  /// Number of items to load per pagination page
  static const int _itemsPerPage = 15;

  /// Cache of rendered ThingPreview widgets to prevent rebuilding
  final Map<String, Widget> _widgetCache = {};

  /// Pagination state
  int _currentPage = 0;

  /// All available thing IDs from the data source
  List<String> _allThingIds = [];

  /// Currently visible subset of thing IDs (paginated)
  List<String> _visibleThingIds = [];

  bool _isLoading = false;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _thingsNotifier = ThingRepository().getThingsOfGroup(widget.groupId);
    _groupNotifier = GroupRepository().get([widget.groupId]).first;

    // Set up scroll controller listener for pagination
    widget.scrollController.addListener(_onScroll);

    // Initialize the list after the first frame renders
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeList();
    });
  }

  @override
  void dispose() {
    widget.scrollController.removeListener(_onScroll);
    _widgetCache.clear();
    super.dispose();
  }

  /// Initializes the list with the first page of data
  void _initializeList() {
    final thingsList = _thingsNotifier.value;
    if (thingsList.isNotEmpty && !_isInitialized) {
      setState(() {
        _allThingIds = thingsList.map((thing) => thing.value.id!).toList();
        _loadInitialItems();
        _isInitialized = true;
      });
    }
  }

  /// Loads the first page of items
  void _loadInitialItems() {
    _currentPage = 0;
    _visibleThingIds = [];

    final int itemCount = _getItemCountForPage(0);
    _visibleThingIds = _allThingIds.sublist(0, itemCount);
  }

  /// Calculates how many items should be shown up to the given page
  int _getItemCountForPage(int page) {
    int itemCount = (page + 1) * _itemsPerPage;
    return itemCount > _allThingIds.length ? _allThingIds.length : itemCount;
  }

  /// Handles scroll events to implement infinite scrolling pagination
  void _onScroll() {
    if (!widget.scrollController.hasClients) return;

    // Load more when user approaches the end (500px buffer)
    final bool nearEnd = widget.scrollController.position.pixels >= widget.scrollController.position.maxScrollExtent - 500;
    final bool hasMoreItems = _currentPage * _itemsPerPage < _allThingIds.length;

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
      final int startIndex = nextPage * _itemsPerPage;
      final int endIndex = _getItemCountForPage(nextPage);

      if (startIndex < _allThingIds.length) {
        setState(() {
          // Add new IDs to the visible set without rebuilding existing items
          _visibleThingIds.addAll(_allThingIds.sublist(startIndex, endIndex));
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

  /// Updates the list when data source changes
  ///
  /// This method is called after the build phase to handle updates
  /// from the ValueListenable without causing rebuild during build
  void _updateListFromDataSource(List<ValueNotifier<ThingFS>> thingsList) {
    if (!_isInitialized || _needsRefresh(thingsList)) {
      // Extract IDs from the updated list
      final List<String> newThingIds = thingsList.map((thing) => thing.value.id!).toList();

      // Clean up widget cache for removed items
      _cleanupCache(newThingIds);

      // Update list state
      setState(() {
        _allThingIds = newThingIds;

        // Reset pagination if significant changes detected
        if (_shouldResetPagination(newThingIds)) {
          _loadInitialItems();
          _isInitialized = true;
        } else if (_visibleThingIds.isNotEmpty) {
          // Keep only valid IDs in the visible list
          _visibleThingIds = _visibleThingIds.where((id) => _allThingIds.contains(id)).toList();
        }
      });
    }
  }

  /// Determines if the list needs a refresh based on changes in data
  bool _needsRefresh(List<ValueNotifier<ThingFS>> thingsList) {
    // Check if the length changed
    if (_allThingIds.length != thingsList.length) return true;

    // In a more complex scenario, we could check content changes too
    return false;
  }

  /// Determines if pagination should be reset based on significant list changes
  bool _shouldResetPagination(List<String> newIds) {
    return !_isInitialized ||
        _visibleThingIds.isEmpty ||
        (newIds.length < _visibleThingIds.length) ||
        // Reset if more than 50% of visible items are no longer valid
        _visibleThingIds.where((id) => !newIds.contains(id)).length > _visibleThingIds.length / 2;
  }

  /// Removes cached widgets for things no longer in the list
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
              child: _buildGroupHeader(context),
            ),

            // Things List or Empty State
            _buildThingsList(),
          ],
        );
      },
    );
  }

  /// Builds the group header section with group information and actions
  Widget _buildGroupHeader(BuildContext context) {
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
  Widget _buildThingsList() {
    // Show loading indicator during initialization
    if (!_isInitialized) {
      return const SliverToBoxAdapter(
        child: Center(child: CircularProgressIndicator()),
      );
    }

    // Show empty state when no things are available
    if (_allThingIds.isEmpty) {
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
        childCount: _visibleThingIds.length + (_currentPage * _itemsPerPage < _allThingIds.length ? 1 : 0),
        // Performance optimizations
        addAutomaticKeepAlives: true,
        addRepaintBoundaries: true,
        addSemanticIndexes: false,
      ),
    );
  }
}
