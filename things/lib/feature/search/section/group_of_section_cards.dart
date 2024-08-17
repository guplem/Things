import "package:flutter/material.dart";
import "package:things/feature/search/search_provider.dart";
import "package:things/feature/search/section/model/search_section.dart";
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
          child: Row(
            children: getProvider<SearchProvider>(context, listen: false, suppressSingletonWarning: true).getGroupedSectionsData(type: type).map((List<String> sectionId) {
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
          ),
        ),
      ],
    );
  }

// Set<Section> sections = getProvider<SearchProvider>(context, listen: false, suppressSingletonWarning: true).getSectionsData(type: SectionType.stat);
}
