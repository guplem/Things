// ignore_for_file: unused_import
import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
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

  @override
  void initState() {
    super.initState();
    textSearchController = TextEditingController();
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

  Widget filters() {
    return SingleChildScrollView(
      child: Column(
        children: searchController.getFiltersBySection().entries.map((entry) {
          final FilterSection section = entry.key;
          final List<String> sectionFiltersIds = entry.value;
          return Column(
            children: [
              Text(localizedFilterSection(context, section), style: Theme.of(context).textTheme.headlineMedium),
              Gap.vertical(),
              ...sectionFiltersIds.map((String filterId) {
                final filter = searchController.getFilterListenable(filterId: filterId);
                return FilterCard(
                  filter: filter,
                  onTap: () => searchController.toggleFilter(filter.value),
                );
              })
            ],
          );
        }).toList(),
      ),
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
      ),
      onChanged: (String value) => searchController.updateSearchText(value),
    );
  }

//
//
//
//
//
//
//
//
//
// OLD CODE, JUST FOR REFERENCE

  // bool filtersOpen = false;

  // Widget oldbuild(BuildContext context) {
  //   return ScaffoldCustom.scrollable(
  //     pageTitle: localizedText(context).thing(2),
  //     appBar: AppBar(title: Text(localizedText(context).thing(2)), actions: [
  //       ValueListenableBuilder<bool>(
  //           valueListenable: SearchService().invalidCaches,
  //           builder: (context, invalidCaches, child) {
  //             if (!invalidCaches) return const SizedBox.shrink();
  //             return IconButton(
  //               onPressed: () => SearchService().updateDisplayedThings(),
  //               icon: const Icon(Icons.refresh_rounded),
  //               tooltip: localizedText(context).refresh,
  //             );
  //           })
  //     ]),
  //     bodyBuilder: (BuildContext context, ScrollController scrollController) {
  //       return DefaultTabController(
  //         length: 2,
  //         child: Column(
  //           mainAxisSize: MainAxisSize.min,
  //           children: [
  //             Column(
  //               mainAxisSize: MainAxisSize.min,
  //               children: [
  //                 Row(
  //                   children: [
  //                     Flexible(
  //                       flex: 3,
  //                       child: searchWidget(),
  //                     ),
  //                     Flexible(
  //                       flex: 2,
  //                       child: ListTile(
  //                         horizontalTitleGap: ThemeCustom.spaceHorizontal,
  //                         // Space between leading and title/subtitle
  //                         minVerticalPadding: 0,
  //                         // Space between title/subtitle and top/bottom edges
  //                         minLeadingWidth: 0,
  //                         // Minimum size of the leading widget
  //                         contentPadding: ThemeCustom.paddingInnerCard,
  //                         // Padding around the card ListTile
  //                         title: Text(localizedText(context).filtersAndStats),
  //                         // subtitle: widget.explanation.isNullOrEmpty ? null : Text(widget.explanation),
  //                         onTap: () => setState(() => filtersOpen = !filtersOpen),
  //                         // Removed to prevent the edits from going away
  //                         leading: const Icon(Icons.filter_alt_rounded),
  //                         trailing: Icon(filtersOpen ? Icons.expand_less_rounded : Icons.expand_more_rounded),
  //                         selected: filtersOpen,
  //                       ),
  //                     ),
  //                   ],
  //                 ),
  //                 if (filtersOpen) const GroupOfSectionCards(type: SectionType.filter),
  //                 if (filtersOpen) const GroupOfSectionCards(type: SectionType.stat),
  //                 const Divider(height: 0),
  //               ],
  //             ),
  //             const Gap.vertical(),
  //             TabBar(
  //               tabs: [
  //                 Tab(
  //                   icon: const Icon(Icons.format_list_bulleted_rounded),
  //                   text: localizedText(context).list,
  //                 ),
  //                 Tab(
  //                   icon: const Icon(Icons.calendar_month_rounded),
  //                   text: localizedText(context).calendar,
  //                 ),
  //               ],
  //             ),
  //             Flexible(
  //               child: ValueListenableBuilder<List<String>>(
  //                   valueListenable: SearchService().displayedThings,
  //                   builder: (BuildContext context, List<String> displayedThings, Widget? child) {
  //                     if (displayedThings.isEmpty) {
  //                       return Center(
  //                         child: ValueListenableBuilder(
  //                           valueListenable: ThingRepository().getAllLoaded,
  //                           builder: (BuildContext context, Set<ValueNotifier<ThingFS>> things, Widget? child) {
  //                             if (things.isEmpty) {
  //                               // No things have been loaded yet
  //                               return const LoadingSpinnerIndicator();
  //                             }
  //                             return ValueListenableBuilder<bool>(
  //                                 valueListenable: SearchService().invalidCaches,
  //                                 builder: (context, invalidCaches, child) {
  //                                   // If the caches are invalid, show a button to refresh the data since no results might be due to the data being outdated
  //                                   if (invalidCaches) {
  //                                     return ElevatedButton.icon(
  //                                       onPressed: () => SearchService().updateDisplayedThings(),
  //                                       icon: const Icon(Icons.refresh_rounded),
  //                                       label: Text(localizedText(context).refresh),
  //                                     );
  //                                   }
  //                                   // No results found
  //                                   return Text(localizedText(context).noResultsFound);
  //                                 });
  //                           },
  //                         ),
  //                       );
  //                     }

  //                     return TabBarView(
  //                       children: [
  //                         ListResults(things: displayedThings),
  //                         Calendar(highlightedThings: displayedThings.toSet()),
  //                       ],
  //                     );
  //                   }),
  //             ),
  //           ],
  //         ),
  //       );
  //     },
  //   );
  // }
}
