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

class ThingsOfGroupList extends StatefulWidget {
  final String groupId;
  final ScrollController scrollController;

  const ThingsOfGroupList({super.key, required this.groupId, required this.scrollController});

  @override
  State<ThingsOfGroupList> createState() => _ThingsOfGroupListState();
}

class _ThingsOfGroupListState extends State<ThingsOfGroupList> {
  late final ValueListenable<List<ValueNotifier<ThingFS>>> _things;
  late final ValueListenable<GroupFS?> _group;

  // Pagination and cached data
  final Map<String, Widget> _thingPreviewCache = {};
  final int _pageSize = 15;
  int _currentPage = 0;
  List<String> _allThingIds = [];
  List<String> _visibleThingIds = [];
  bool _isLoading = false;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _things = ThingRepository().getThingsOfGroup(widget.groupId);
    _group = GroupRepository().get([widget.groupId]).first;

    // Set up scroll controller listener for pagination
    widget.scrollController.addListener(_scrollListener);

    // Initialize the list
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeList();
    });
  }

  void _initializeList() {
    final thingsList = _things.value;
    if (thingsList.isNotEmpty && !_initialized) {
      setState(() {
        _allThingIds = thingsList.map((thing) => thing.value.id!).toList();
        _loadInitialItems();
        _initialized = true;
      });
    }
  }

  void _loadInitialItems() {
    _currentPage = 0;
    _visibleThingIds = [];

    int endIndex = _pageSize;
    if (endIndex > _allThingIds.length) {
      endIndex = _allThingIds.length;
    }

    _visibleThingIds = _allThingIds.sublist(0, endIndex);
  }

  void _scrollListener() {
    if (!widget.scrollController.hasClients) return;

    if (widget.scrollController.position.pixels >= widget.scrollController.position.maxScrollExtent - 500 && !_isLoading && _currentPage * _pageSize < _allThingIds.length) {
      _loadMoreItems();
    }
  }

  void _loadMoreItems() {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
    });

    // Schedule loading for next frame to prevent UI lag
    Future.microtask(() {
      if (!mounted) return;

      int nextPage = _currentPage + 1;
      int startIndex = nextPage * _pageSize;
      int endIndex = (nextPage + 1) * _pageSize;

      if (endIndex > _allThingIds.length) {
        endIndex = _allThingIds.length;
      }

      if (startIndex < _allThingIds.length) {
        setState(() {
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

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<ValueNotifier<ThingFS>>>(
      valueListenable: _things,
      builder: (context, thingsList, _) {
        // Only update the full list when the data changes, not on every rebuild
        if (!_initialized || _allThingIds.length != thingsList.length) {
          // Delayed update to avoid build phase issues
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              setState(() {
                _allThingIds = thingsList.map((thing) => thing.value.id!).toList();

                // If this is a fresh load or the list changed dramatically, reload from start
                if (!_initialized || _visibleThingIds.isEmpty || (_allThingIds.length < _visibleThingIds.length)) {
                  _loadInitialItems();
                  _initialized = true;
                }
              });
            }
          });
        }

        return CustomScrollView(
          controller: widget.scrollController,
          cacheExtent: 1000,
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // Group Header
            SliverToBoxAdapter(
              child: SmartPaddingCenterColumn(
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
                              " ${thingsList.length} ${localizedText(context).thing(thingsList.length)}",
                              style: Theme.of(context).textTheme.titleSmall,
                            ),
                            const Gap.vertical(),
                          ],
                        );
                      }),
                ),
              ),
            ),

            // Empty State or List of Things
            _allThingIds.isEmpty
                ? SliverToBoxAdapter(
                    child: SmartPaddingCenterColumn(
                      child: Text(localizedText(context).noSomethingHaveBeenCreated(localizedText(context).thing(2))),
                    ),
                  )
                : SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        // Display loading indicator at the end
                        if (index == _visibleThingIds.length) {
                          return _isLoading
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
                        _thingPreviewCache[thingId] ??= RepaintBoundary(
                          child: SmartPaddingCenterColumn(
                            child: ThingPreview(
                              key: ValueKey(thingId),
                              thingId: thingId,
                            ),
                          ),
                        );

                        return _thingPreviewCache[thingId]!;
                      },
                      // +1 for the loading indicator
                      childCount: _visibleThingIds.length + (_currentPage * _pageSize < _allThingIds.length ? 1 : 0),
                      // Performance optimizations
                      addAutomaticKeepAlives: true,
                      addRepaintBoundaries: true,
                      addSemanticIndexes: false,
                    ),
                  ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    widget.scrollController.removeListener(_scrollListener);
    _thingPreviewCache.clear();
    super.dispose();
  }
}
