import "package:flutter/material.dart";
import "package:things/feature/search/section/model/section_fs.dart";
import "package:things/feature/search/section/section_card.dart";
import "package:things/feature/thing/model/thing_fs.dart";

class GroupOfSectionCards extends StatelessWidget {
  const GroupOfSectionCards({super.key, required this.sections, required this.things, required this.onUpdate, required this.sectionType});

  final Set<SectionFS> sections;
  final Set<ThingFS> things;
  final void Function({Set<SectionFS>? newSections }) onUpdate;
  final SectionType sectionType;

  @override
  Widget build(BuildContext context) {
    List<SectionFS> sortedSections = List.from(sections.where((element) => element.type == sectionType));
    sortedSections.sort((SectionFS a, SectionFS b) => a.sortIndex - b.sortIndex);

    return Column(
      children: [
        Text(sectionType.name),
        Text("elements: ${sortedSections.length}"),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: sortedSections.map((SectionFS section) {
              return SectionCard(
                section: section,
                allThings: things,
                onUpdate: (SectionFS newFilter) {
                  Set<SectionFS> newSections = Set.from(sections);
                  newSections.remove(section);
                  newSections.add(newFilter);
                  onUpdate(newSections: newSections);
                },
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}
