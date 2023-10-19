// ignore_for_file: unused_import
import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "package:provider/provider.dart";
import "package:things/feature/calendar/calendar.dart";
import "package:things/feature/search/search_provider.dart";
import "package:things/feature/search/section/group_of_section_cards.dart";
import "package:things/feature/search/section/model/section_fs.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/feature/search/list_results.dart";
import "package:things/theme/theme_custom.dart";

@RoutePage()
class SearchScreen extends StatefulWidget {
  final Set<SectionFS> sections;

  const SearchScreen({Key? key, required this.sections}) : super(key: key);

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  SearchProvider? provider;
  late TextEditingController textSearchController;
  bool filtersOpen = false;

  @override
  void initState() {
    super.initState();
    textSearchController = TextEditingController();
  }

  @override
  Widget build(BuildContext context) {
    return Provider(
      create: (context) {
        SearchProvider provider = SearchProvider(sections: widget.sections);
        WidgetsBinding.instance.addPostFrameCallback((_) async {
          setState(() => this.provider = provider);
        });
        return provider;
      },
      child: ScaffoldCustom.scrollable(
        pageTitle: localizedText(context).thing(2),
        appBar: AppBar(title: Text(localizedText(context).thing(2)), actions: [
          IconButton(
            onPressed: provider == null ? null : () async => provider!.updateDisplayedThings(),
            icon: const Icon(Icons.refresh_rounded),
            tooltip: localizedText(context).refresh,
          )
        ]),
        bodyBuilder: (BuildContext context, ScrollController scrollController) {
          return DefaultTabController(
            length: 2,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          flex: 3,
                          child: searchWidget(),
                        ),
                        Flexible(
                          flex: 2,
                          child: ListTile(
                            horizontalTitleGap: ThemeCustom.spaceHorizontal,
                            // Space between leading and title/subtitle
                            minVerticalPadding: 0,
                            // Space between title/subtitle and top/bottom edges
                            minLeadingWidth: 0,
                            // Minimum size of the leading widget
                            contentPadding: ThemeCustom.paddingInnerCard,
                            // Padding around the card ListTile
                            title: Text(localizedText(context).filtersAndStats),
                            // subtitle: widget.explanation.isNullOrEmpty ? null : Text(widget.explanation),
                            onTap: () => setState(() => filtersOpen = !filtersOpen),
                            // Removed to prevent the edits from going away
                            leading: const Icon(Icons.filter_alt_rounded),
                            trailing: Icon(filtersOpen ? Icons.expand_less_rounded : Icons.expand_more_rounded),
                            selected: filtersOpen,
                          ),
                        ),
                      ],
                    ),
                    if (filtersOpen) const GroupOfSectionCards(type: SectionType.filter),
                    if (filtersOpen) const GroupOfSectionCards(type: SectionType.stat),
                    const Divider(height: 0),
                  ],
                ),
                const Gap.vertical(),
                if (filtersOpen) searchWidget(),
                TabBar(
                  tabs: [
                    Tab(
                      icon: const Icon(Icons.list_rounded),
                      text: localizedText(context).list,
                    ),
                    Tab(
                      icon: const Icon(Icons.calendar_month_rounded),
                      text: localizedText(context).calendar,
                    ),
                  ],
                ),
                ValueListenableBuilder<List<ThingFS>>(
                    valueListenable: getProvider<SearchProvider>(context, listen: true).displayedThings,
                    builder: (BuildContext context, List<ThingFS> things, Widget? child) {
                      return Flexible(
                        child: TabBarView(
                          children: [
                            Flexible(child: ListResults(things: things)),
                            Flexible(child: Calendar(highlightedThings: things)),
                          ],
                        ),
                      );
                    }),
              ],
            ),
          );
        },
      ),
    );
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
            provider?.updateSearchText(null);
            textSearchController.clear();
          },
          icon: const Icon(Icons.clear_rounded),
        ),
      ),
      onChanged: (String value) => provider?.updateSearchText(value),
    );
  }
}
