import "package:flutter/material.dart";
import "package:things/feature/search/search_service.dart";
import "package:things/feature/search/section/model/search_section.dart";
import "package:things/feature/search/section/section_card.dart";
import "package:things/flutter_essentials/library.dart";

class GroupOfSectionCards extends StatelessWidget {
  const GroupOfSectionCards({super.key, required this.type});

  final SectionType type;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.vertical,
      child: Column(
        children: SearchService().getGroupedSectionsData(type: type).map((List<String> sectionId) {
          return Column(
            children: [
              Text("Section type: $type"),
              Gap.vertical(),
              ...sectionId.map((String sectionId) {
                return Column(
                  children: [
                    SectionCard(
                      sectionId: sectionId,
                    ),
                  ],
                );
              })
            ],
          );
        }).toList(),
      ),
    );
  }

// Set<Section> sections = getProvider<SearchProvider>(context, listen: false, suppressSingletonWarning: true).getSectionsData(type: SectionType.stat);
}
