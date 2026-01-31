// ignore_for_file: unused_import
import "dart:async";

import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "package:provider/provider.dart";
import "package:things/data/firestore_document.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/flutter_essentials/widgets/page_layout.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/module/search/search_controller.dart";
import "package:things/module/search/section/filter_toggle.dart";
import "package:things/module/search/section/model/search_filter.dart";
import "package:things/module/thing/data/thing_fs.dart";
import "package:things/module/thing/data/thing_repository.dart";
import "package:things/module/thing/thing_preview.dart";
import "package:things/theme/app_icons.dart";
import "package:things/theme/theme_custom.dart";

@RoutePage()
class SearchPage extends StatefulWidget {
  const SearchPage({super.key, this.preselectedFilters});

  final List<String>? preselectedFilters;

  @override
  State<SearchPage> createState() => _SearchPageState();

  static List<String> defaultEnabledFiltersWith(List<String> additionalFilters) {
    return <String>[...additionalFilters, ...SearchPage.defaultEnabledFilters];
  }

  static const defaultEnabledFilters = <String>[
    SearchFilter.notDeletedId,
    SearchFilter.statusTemporallyFinishedId,
    SearchFilter.statusOngoingId,
    SearchFilter.statusNotStartedId,
    SearchFilter.statusBlockedId,
    SearchFilter.statusToDoId,
  ];
}

class _SearchPageState extends State<SearchPage> {
  late TextEditingController textSearchController;
  late final ThingsSearchController searchController = ThingsSearchController(
    preselectedFilters: widget.preselectedFilters ?? SearchPage.defaultEnabledFilters,
  );
  Timer? _debounce;
  String _searchText = "";

  @override
  void initState() {
    super.initState();
    textSearchController = TextEditingController();
    textSearchController.addListener(() {
      setState(() {
        _searchText = textSearchController.text;
      });
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    textSearchController.dispose();
    searchController.dispose();
    super.dispose();
  }

  bool _isSmallPage(BuildContext context) {
    return MediaQuery.of(context).size.width < 800;
  }

  void _onSearchTextChanged(String value) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      searchController.updateSearchText(value);
    });
  }

  void _showFiltersDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(localizedText(context).filtersAndStats),
        content: SizedBox(
          width: MediaQuery.of(context).size.width * 0.8,
          child: SingleChildScrollView(child: _filtersWidget(isWrap: true)),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text(localizedText(context).close))],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PageLayout(
      appBarContents: _searchWidget(),
      tabs: [
        PageLayoutItem(
          title: localizedText(context).search,
          icon: AppIcons.search,
          bodyBuilder: (context, scrollController) => ValueListenableBuilder(
            valueListenable: searchController.displayedThings,
            builder: (context, List<ValueNotifier<ThingFS?>> displayedThings, child) {
              return Align(
                alignment: Alignment.topCenter,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (!_isSmallPage(context)) child!,
                    Expanded(child: _results(scrollController, displayedThings)),
                  ],
                ),
              );
            },
            child: SingleChildScrollView(
              child: Padding(padding: ThemeCustom.paddingStandard, child: _filtersWidget()),
            ),
          ),
        ),
      ],
      pageTitle: localizedText(context).thing(2),
    );
  }

  Widget _results(ScrollController scrollController, List<ValueNotifier<ThingFS?>> displayedThings) {
    if (displayedThings.isEmpty) {
      return Center(child: Text(localizedText(context).noResultsFound));
    }
    return ListView.builder(
      itemCount: displayedThings.length,
      controller: scrollController,
      // Use addAutomaticKeepAlives and addRepaintBoundaries for better list performance
      addAutomaticKeepAlives: true,
      addRepaintBoundaries: true,
      itemBuilder: (context, index) {
        final ValueNotifier<ThingFS?> thingNotifier = displayedThings[index];
        // Use ValueListenableBuilder to avoid rebuilding the entire list when a single item changes
        return ValueListenableBuilder<ThingFS?>(
          valueListenable: thingNotifier,
          builder: (context, thing, _) {
            final String thingId = thing?.id ?? "";
            if (thingId.isEmpty) return const SizedBox.shrink();
            return ThingPreview(thingId: thingId, key: ValueKey(thingId));
          },
        );
      },
    );
  }

  Widget _searchWidget() {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: textSearchController,
            decoration: InputDecoration(
              contentPadding: const EdgeInsets.all(0),
              labelText: localizedText(context).search,
              hintText: localizedText(context).searchSomething(localizedText(context).thing(2)),
              prefixIcon: const Icon(AppIcons.search),
              suffixIcon: IconButton(
                onPressed: () {
                  searchController.updateSearchText(null);
                  textSearchController.clear();
                },
                icon: const Icon(AppIcons.clear),
              ),
              floatingLabelBehavior: FloatingLabelBehavior.never,
              border: OutlineInputBorder(borderRadius: ThemeCustom.borderRadiusFullyRounded),
            ),
            onChanged: _onSearchTextChanged,
          ),
        ),
        if (_isSmallPage(context))
          IconButton(icon: const Icon(AppIcons.filter), onPressed: _showFiltersDialog, tooltip: localizedText(context).filters),
      ],
    );
  }

  Widget _filtersWidget({bool isWrap = false}) {
    return ValueListenableBuilder(
      valueListenable: searchController.filters,
      builder: (context, Set<ValueNotifier<SearchFilter>> filtersSet, _) {
        // Pre-compute the filters grouped by section once per build
        final Map<FilterSection, List<String>> filtersBySection = searchController.getFiltersBySection();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Sort by section at the top
            _sortByWidget(),
            Gap.verticalNewSection(),

            // Filters by section - use keys for better widget recycling
            ...filtersBySection.entries.map((entry) {
              final FilterSection section = entry.key;
              final List<String> sectionFiltersIds = entry.value;
              return _FilterSectionWidget(
                key: ValueKey(section),
                section: section,
                filterIds: sectionFiltersIds,
                searchController: searchController,
                isWrap: isWrap,
              );
            }),
          ],
        );
      },
    );
  }

  Widget _sortByWidget() {
    final bool hasSearchText = _searchText.isNotEmpty;

    return ValueListenableBuilder(
      valueListenable: searchController.sortingMethod,
      builder: (context, SortingMethod currentSorting, _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(localizedText(context).sortBy, style: Theme.of(context).textTheme.headlineMedium),
            Gap.vertical(),
            SegmentedButton<SortingMethod>(
              segments: <ButtonSegment<SortingMethod>>[
                ButtonSegment<SortingMethod>(
                  value: SortingMethod.updateDate,
                  label: Text(localizedText(context).sortByUpdateDate),
                  icon: const Icon(Icons.update_rounded),
                ),
                ButtonSegment<SortingMethod>(
                  value: SortingMethod.prioritization,
                  label: Text(localizedText(context).sortByPrioritization),
                  icon: const Icon(AppIcons.importance),
                ),
              ],
              selected: <SortingMethod>{currentSorting},
              onSelectionChanged: hasSearchText
                  ? null // Disable when searching by text
                  : (Set<SortingMethod> newSelection) {
                      searchController.updateSortingMethod(newSelection.first);
                    },
            ),
          ],
        );
      },
    );
  }
}

/// Optimized widget for displaying a section of filters
/// Uses ValueListenableBuilder for each individual filter to minimize rebuilds
class _FilterSectionWidget extends StatelessWidget {
  const _FilterSectionWidget({super.key, required this.section, required this.filterIds, required this.searchController, required this.isWrap});

  final FilterSection section;
  final List<String> filterIds;
  final ThingsSearchController searchController;
  final bool isWrap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(localizedFilterSection(context, section), style: Theme.of(context).textTheme.headlineMedium),
        Gap.vertical(),
        if (isWrap)
          Wrap(
            direction: Axis.horizontal,
            runAlignment: WrapAlignment.start,
            alignment: WrapAlignment.start,
            spacing: ThemeCustom.spaceHorizontal,
            runSpacing: ThemeCustom.spaceVertical,
            children: filterIds.map((String filterId) => _buildFilterToggle(filterId)).toList(),
          )
        else
          ...filterIds.map((String filterId) {
            return Padding(
              padding: const EdgeInsets.only(bottom: ThemeCustom.spaceVertical),
              child: _buildFilterToggle(filterId),
            );
          }),
        Gap.verticalNewSection(),
      ],
    );
  }

  Widget _buildFilterToggle(String filterId) {
    final ValueNotifier<SearchFilter> filter = searchController.getFilterListenable(filterId: filterId);
    return FilterToggle(key: ValueKey(filterId), filter: filter, onTap: () => searchController.toggleFilter(filter.value));
  }
}
