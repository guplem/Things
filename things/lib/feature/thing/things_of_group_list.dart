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

  late final ValueListenable<List<ValueNotifier<ThingFS>>> _things;
  late final ValueListenable<GroupFS?> _group;

  // Pagination configuration
  static const int _pageSize = 15; // Number of items to load per page

  // Cache for rendered ThingPreview widgets to prevent rebuilding
  final Map<String, Widget> _renderedThingPreviews = {};

  // Pagination state
  int _currentPage = 0;
  List<String> _allThingIds = []; // All available thing IDs
  List<String> _visibleThingIds = []; // Currently visible subset of IDs
  bool _isLoadingMoreItems = false;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _things = ThingRepository().getThingsOfGroup(widget.groupId);
    _group = GroupRepository().get([widget.groupId]).first;

    // Set up scroll controller listener for pagination
    widget.scrollController.addListener(_handleScroll);

    // Initialize the list after the first frame renders
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeList();
    });
  }

  @override
  void dispose() {
    widget.scrollController.removeListener(_handleScroll);
    _renderedThingPreviews.clear();
    super.dispose();
  }

  /// Initialize the list with first page of data
  void _initializeList() {
    final thingsList = _things.value;
    if (thingsList.isNotEmpty && !_isInitialized) {
      setState(() {
        _allThingIds = thingsList.map((thing) => thing.value.id!).toList();
        _loadFirstPage();
        _isInitialized = true;
      });
    }
  }

  /// Load the first page of items
  void _loadFirstPage() {
    _currentPage = 0;
    _visibleThingIds = [];

    final int endIndex = _calculateEndIndex(0);
    _visibleThingIds = _allThingIds.sublist(0, endIndex);
  }

  /// Calculate the end index for a page, ensuring it's within bounds
  int _calculateEndIndex(int page) {
    int endIndex = (page + 1) * _pageSize;
    return endIndex > _allThingIds.length ? _allThingIds.length : endIndex;
  }

  /// Scroll handler that triggers pagination when near the end of the list
  void _handleScroll() {
    if (!widget.scrollController.hasClients) return;

    // Load more items when approaching the end of the list (500px buffer)
    final bool nearEnd = widget.scrollController.position.pixels >= widget.scrollController.position.maxScrollExtent - 500;
    final bool hasMoreItems = _currentPage * _pageSize < _allThingIds.length;

    if (nearEnd && !_isLoadingMoreItems && hasMoreItems) {
      _loadNextPage();
    }
  }

  /// Load the next page of items with minimal UI impact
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

      if (startIndex < _allThingIds.length) {
        setState(() {
          // Add new IDs to the visible set
          _visibleThingIds.addAll(_allThingIds.sublist(startIndex, endIndex));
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

  /// Creates and caches a ThingPreview widget for best performance
  Widget _createOrGetCachedThingPreview(String thingId) {
    // Return cached version if available
    if (_renderedThingPreviews.containsKey(thingId)) {
      return _renderedThingPreviews[thingId]!;
    }

    // Create new widget with performance optimizations
    final Widget preview = RepaintBoundary(
      child: SmartPaddingCenterColumn(
        child: ThingPreview(
          key: ValueKey(thingId),
          thingId: thingId,
        ),
      ),
    );

    // Cache the widget for future use
    _renderedThingPreviews[thingId] = preview;
    return preview;
  }

  /// Cleans up the widget cache by removing IDs no longer in the full list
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

    return ValueListenableBuilder<List<ValueNotifier<ThingFS>>>(
      valueListenable: _things,
      builder: (context, thingsList, _) {
        // Process list updates when data changes
        if (!_isInitialized || _needsListRefresh(thingsList)) {
          // Get new IDs from the updated list
          final List<String> newThingIds = thingsList.map((thing) => thing.value.id!).toList();

          // Clean up widget cache for removed items
          _cleanupWidgetCache(newThingIds);

          // Update the list after the build phase completes
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              setState(() {
                _allThingIds = newThingIds;

                // Reset pagination if significant changes detected
                if (_shouldResetPagination(newThingIds)) {
                  _loadFirstPage();
                  _isInitialized = true;
                }
              });
            }
          });
        }

        return CustomScrollView(
          controller: widget.scrollController,
          cacheExtent: 1000, // Cache more items for smoother scrolling
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // Group Header
            SliverToBoxAdapter(
              child: _buildGroupHeader(context),
            ),

            // Empty State or List of Things
            _buildThingsList(),
          ],
        );
      },
    );
  }

  /// Determines if the list needs a refresh based on changes in data
  bool _needsListRefresh(List<ValueNotifier<ThingFS>> thingsList) {
    // Check if the length changed
    if (_allThingIds.length != thingsList.length) return true;

    // More advanced logic could be added here to detect content changes
    // even when the list length remains the same
    return false;
  }

  /// Determines if pagination should be reset based on significant list changes
  bool _shouldResetPagination(List<String> newIds) {
    return !_isInitialized || _visibleThingIds.isEmpty || (newIds.length < _visibleThingIds.length);
  }

  /// Builds the group header section with group information
  Widget _buildGroupHeader(BuildContext context) {
    return SmartPaddingCenterColumn(
      child: Padding(
        padding: const EdgeInsets.only(top: ThemeCustom.spaceVertical),
        child: ValueListenableBuilder<GroupFS?>(
            valueListenable: _group,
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
                    " ${_things.value.length} ${localizedText(context).thing(_things.value.length)}",
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const Gap.vertical(),
                ],
              );
            }),
      ),
    );
  }

  /// Builds either an empty state or the paginated list of things
  Widget _buildThingsList() {
    if (_allThingIds.isEmpty) {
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
                  ))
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
        childCount: _visibleThingIds.length + (_currentPage * _pageSize < _allThingIds.length ? 1 : 0),
        // Performance optimizations
        addAutomaticKeepAlives: true,
        addRepaintBoundaries: true,
        addSemanticIndexes: false,
      ),
    );
  }
}
