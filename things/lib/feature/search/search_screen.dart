// ignore_for_file: unused_import
import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "dart:async";
import "package:provider/provider.dart";
import "package:things/data/firestore_document.dart";
import "package:things/feature/calendar/calendar.dart";
import "package:things/feature/search/search_controller.dart";
import "package:things/feature/search/section/filter_card.dart";
import "package:things/feature/search/section/model/search_filter.dart";
import "package:things/feature/thing/data/thing_fs.dart";
import "package:things/feature/thing/data/thing_repository.dart";
import "package:things/feature/thing/thing_preview.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/flutter_essentials/widgets/page_layout.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/theme/theme_custom.dart";

@RoutePage()
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, this.preselectedFilters});

  final List<String>? preselectedFilters;

  @override
  State<SearchScreen> createState() => _SearchScreenState();

  static List<String> defaultEnabledFiltersWith(List<String> additionalFilters) {
    return <String>[
      ...additionalFilters,
      ...SearchScreen.defaultEnabledFilters,
    ];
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

class _SearchScreenState extends State<SearchScreen> {
  late TextEditingController textSearchController;
  late final ThingsSearchController searchController = ThingsSearchController(
    ThingRepository().getAllLoaded,
    preselectedFilters: widget.preselectedFilters ?? SearchScreen.defaultEnabledFilters,
  );
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    textSearchController = TextEditingController();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    textSearchController.dispose();
    searchController.dispose();
    super.dispose();
  }

  bool _isSmallScreen(BuildContext context) {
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
          child: SingleChildScrollView(
            child: _filtersWidget(isWrap: true),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(localizedText(context).close),
          ),
        ],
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
          icon: Icons.search,
          bodyBuilder: (context, scrollController) => ValueListenableBuilder(
            valueListenable: searchController.displayedThings,
            builder: (context, List<ValueNotifier<ThingFS?>> displayedThings, child) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (!_isSmallScreen(context)) child!,
                  Expanded(child: _results(scrollController, displayedThings)),
                ],
              );
            },
            child: SingleChildScrollView(
              child: Padding(
                padding: ThemeCustom.paddingStandard,
                child: _filtersWidget(),
              ),
            ),
          ),
        ),
      ],
      pageTitle: localizedText(context).thing(2),
    );
  }

  Widget _results(ScrollController scrollController, List<ValueNotifier<ThingFS?>> displayedThings) {
    if (displayedThings.isEmpty) {
      return Center(
        child: Text(localizedText(context).noResultsFound),
      );
    }
    // return SizedBox.shrink();
    return Expanded(
        child: ListView.builder(
      shrinkWrap: true,
      itemCount: displayedThings.length,
      controller: scrollController,
      itemBuilder: (context, index) {
        final thingId = displayedThings[index].value.idSafe;
        return ThingPreview(thingId: thingId, key: ValueKey(thingId));
      },
    ));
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
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: IconButton(
                onPressed: () {
                  searchController.updateSearchText(null);
                  textSearchController.clear();
                },
                icon: const Icon(Icons.clear_rounded),
              ),
              floatingLabelBehavior: FloatingLabelBehavior.never,
              border: OutlineInputBorder(borderRadius: ThemeCustom.borderRadiusFullyRounded),
            ),
            onChanged: _onSearchTextChanged,
          ),
        ),
        if (_isSmallScreen(context))
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFiltersDialog,
            tooltip: localizedText(context).filters,
          ),
      ],
    );
  }

  Widget _filtersWidget({bool isWrap = false}) {
    return ValueListenableBuilder(
        valueListenable: searchController.filters,
        builder: (context, _, __) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: searchController.getFiltersBySection().entries.map((entry) {
              final FilterSection section = entry.key;
              final List<String> sectionFiltersIds = entry.value;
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
                      children: sectionFiltersIds.map((String filterId) {
                        final filter = searchController.getFilterListenable(filterId: filterId);
                        return FilterCard(
                          filter: filter,
                          onTap: () => searchController.toggleFilter(filter.value),
                        );
                      }).toList(),
                    )
                  else
                    ...sectionFiltersIds.map((String filterId) {
                      final filter = searchController.getFilterListenable(filterId: filterId);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: ThemeCustom.spaceVertical),
                        child: FilterCard(
                          filter: filter,
                          onTap: () => searchController.toggleFilter(filter.value),
                        ),
                      );
                    }),
                  Gap.verticalNewSection(),
                ],
              );
            }).toList(),
          );
        });
  }
}
