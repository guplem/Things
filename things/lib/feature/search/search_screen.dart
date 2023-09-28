import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "package:provider/provider.dart";
import "package:things/feature/search/search_provider.dart";
import "package:things/feature/search/section/group_of_section_cards.dart";
import "package:things/feature/search/section/model/section_fs.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";

@RoutePage()
class SearchScreen extends StatefulWidget {
  final Set<SectionFS>? sections;

  const SearchScreen({Key? key, required this.sections}) : super(key: key);

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (BuildContext context) => SearchProvider(context),
      child: ScaffoldCustom.scrollable(
        pageTitle: localizedText(context).thing(2),
        appBar: AppBar(title: Text(localizedText(context).thing(2)), actions: [
          IconButton(
            onPressed: () async => getProvider<SearchProvider>(context, listen: false).updateDisplayedThings(),
            icon: const Icon(Icons.refresh_rounded),
            tooltip: localizedText(context).refresh,
          )
        ]),
        bodyBuilder: (BuildContext context, ScrollController scrollController) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const GroupOfSectionCards(type: SectionType.filter),
              const GroupOfSectionCards(type: SectionType.stat),
              Flexible(
                child: Builder(builder: (context) {
                  Set<ThingFS> things = getProvider<SearchProvider>(context, listen: true).displayedThings.value;
                  return ListView.builder(
                    shrinkWrap: true,
                    itemCount: things.length,
                    itemBuilder: (BuildContext context, int index) {
                      return Text(things.elementAt(index).nameFormatted);
                    },
                  );
                }),
              ),
            ],
          );
        },
      ),
    );
  }
}
