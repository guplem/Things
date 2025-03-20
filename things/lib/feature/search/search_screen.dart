// ignore_for_file: unused_import
import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "dart:async";
import "package:provider/provider.dart";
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
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final Set<SearchFilter> sections = SearchFilter.defaultFilters();
  late TextEditingController textSearchController;
  late final ThingsSearchController searchController = ThingsSearchController(ThingRepository().getAllLoaded);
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
    super.dispose();
  }

  void _onSearchTextChanged(String value) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      searchController.updateSearchText(value);
    });
  }

  @override
  Widget build(BuildContext context) {
    return PageLayout(
      appBarContents: searchWidget(),
      tabs: [
        PageLayoutItem(
          title: "Search",
          icon: Icons.search,
          bodyBuilder: (context, scrollController) => ValueListenableBuilder(
            valueListenable: searchController.displayedThings,
            builder: (context, List<ValueNotifier<ThingFS>> displayedThings, child) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  filters(),
                  Expanded(child: results(scrollController, displayedThings)),
                ],
              );
            },
          ),
        ),
      ],
      pageTitle: localizedText(context).thing(2),
    );
  }

  Widget results(ScrollController scrollController, List<ValueNotifier<ThingFS>> displayedThings) {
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
        final thingId = displayedThings[index].value.id;
        return ThingPreview(thingId: thingId!, key: ValueKey(thingId));
      },
    ));
  }

  Widget searchWidget() {
    return TextField(
      controller: textSearchController,
      decoration: InputDecoration(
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
    );
  }

  Widget filters() {
    return SingleChildScrollView(
      child: Padding(
        padding: ThemeCustom.paddingStandard,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: searchController.getFiltersBySection().entries.map((entry) {
            final FilterSection section = entry.key;
            final List<String> sectionFiltersIds = entry.value;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(localizedFilterSection(context, section), style: Theme.of(context).textTheme.headlineMedium),
                Gap.vertical(),
                ...sectionFiltersIds.map((String filterId) {
                  final filter = searchController.getFilterListenable(filterId: filterId);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: ThemeCustom.spaceVertical),
                    child: FilterCard(
                      filter: filter,
                      onTap: () => searchController.toggleFilter(filter.value),
                    ),
                  );
                })
              ],
            );
          }).toList(),
        ),
      ),
    );
  }
}
