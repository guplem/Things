import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "package:things/feature/search/section/group_of_section_cards.dart";
import "package:things/feature/search/section/model/section_fs.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/feature/auth/logged_user_provider.dart";
import "package:things/feature/dependency/model/dependency_fs.dart";
import "package:things/feature/thing/thing_preview.dart";

@RoutePage()
class SearchScreen extends StatefulWidget {
  final Set<SectionFS>? sections;

  const SearchScreen({Key? key, required this.sections}) : super(key: key);

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final Set<SectionFS> sections = {};
  final Set<ThingFS> thingsToDisplay = {};

  @override
  void initState() {
    super.initState();
    // Next frame
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      Set<SectionFS> initialSections = (widget.sections != null && widget.sections!.isNotEmpty) ? widget.sections! : SectionFS.defaultSections(context);
      await _updateThingsToDisplay(newSections: initialSections);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Builder(builder: (context) {
      return ScaffoldCustom.scrollable(
        pageTitle: localizedText(context).thing(2),
        appBar: AppBar(title: Text(localizedText(context).thing(2)), actions: [
          IconButton(
            onPressed: () async => await _updateThingsToDisplay(newSections: sections),
            icon: const Icon(Icons.refresh_rounded),
            tooltip: localizedText(context).refresh,
          )
        ]),
        bodyBuilder: (BuildContext context, ScrollController scrollController) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              GroupOfSectionCards(sections: sections, thingsToDisplay: thingsToDisplay, onUpdate: _updateThingsToDisplay, sectionType: SectionType.filter),
              GroupOfSectionCards(sections: sections, thingsToDisplay: thingsToDisplay, onUpdate: _updateThingsToDisplay, sectionType: SectionType.stat),
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: thingsToDisplay.length,
                  itemBuilder: (BuildContext context, int index) {
                    return Text(thingsToDisplay.elementAt(index).nameFormatted);
                    // return SmartPaddingCenterColumn(
                    //   child: ThingPreview(
                    //     thing: thingsToDisplay.elementAt(index),
                    //     bidirectionalDependencies: LoggedUserProvider.instance.dependencies.where((element) {
                    //       return DependencyFS.isThingRequired(element, thingsToDisplay.elementAt(index).asRef()) || DependencyFS.isThingDependent(element, thingsToDisplay.elementAt(index).asRef());
                    //     }).toSet(),
                    //   ),
                    // );
                  },
                ),
              ),
            ],
          );
        },
      );
    });
  }

  Future<void> _updateThingsToDisplay({required Set<SectionFS> newSections}) async {
    setState(() {
      sections.clear();
      sections.addAll(newSections);
    });
    await SectionFS.getMatchingAny(sections: sections).then((Set<ThingFS> matching) {
      try {
        setState(() {
          thingsToDisplay.clear();
          thingsToDisplay.addAll(matching);
        });
      } catch (e) {
        Debug.logWarning(true, "Error while updating things to display: $e");
      }
    });
  }
}
