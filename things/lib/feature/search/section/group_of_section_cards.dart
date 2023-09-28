import "package:flutter/material.dart";
import "package:things/feature/search/search_provider.dart";
import "package:things/feature/search/section/model/section_fs.dart";
import "package:things/feature/search/section/section_card.dart";
import "package:things/flutter_essentials/library.dart";

class GroupOfSectionCards extends StatelessWidget {
  const GroupOfSectionCards({super.key, required this.type});

  final SectionType type;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Builder(
            builder: (BuildContext context) {
              return Row(
                children: getSplitSectionsIDs(context).map((List<String> sectionId) {
                  return OutlinedCard(
                    child: Row(
                      children: sectionId.map((String sectionId) {
                        return SectionCard(
                          sectionId: sectionId,
                        );
                      }).toList(),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ),
      ],
    );
  }

  List<List<String>> getSplitSectionsIDs(BuildContext context) {
    Set<SectionFS> sections = getProvider<SearchProvider>(context, listen: false, suppressSingletonWarning: true).getSectionsData(type: SectionType.stat);
    sections.removeWhere((element) => element.id == null);
    List<List<SectionFS>> splitSections = [];
    for (var section in sections) {
      if (splitSections.any((element) => element.first.sectionOf == section.sectionOf)) {
        splitSections.firstWhere((element) => element.first.sectionOf == section.sectionOf).add(section);
      } else {
        splitSections.add([section]);
      }
    }
    for (var element in splitSections) {
      element.sort((SectionFS a, SectionFS b) => a.sortIndex - b.sortIndex);
    }
    splitSections.sort((List<SectionFS> a, List<SectionFS> b) => a.first.sortIndex - b.first.sortIndex);
    return splitSections.map((e) => e.map((e) => e.id!).toList()).toList();
  }
}
