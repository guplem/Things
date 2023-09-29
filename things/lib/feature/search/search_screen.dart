// ignore_for_file: unused_import

import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "package:provider/provider.dart";
import "package:things/feature/search/search_provider.dart";
import "package:things/feature/search/section/group_of_section_cards.dart";
import "package:things/feature/search/section/model/section_fs.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/feature/search/list_results.dart";

@RoutePage()
class SearchScreen extends StatefulWidget {
  final Set<SectionFS> sections;

  const SearchScreen({Key? key, required this.sections}) : super(key: key);

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider(create: (context) => SearchProvider(sections: widget.sections)),
      ],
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
          return const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              GroupOfSectionCards(type: SectionType.filter),
              GroupOfSectionCards(type: SectionType.stat),
              ListResults(),
              Text("--- END of elements in search scene --- ")
            ],
          );
        },
      ),
    );
  }
}
