import "package:flutter/material.dart";
import "package:things/feature/search/section/model/section_fs.dart";
import "package:things/feature/search/section/section_card.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/flutter_essentials/library.dart";

class GroupOfSectionCards extends StatelessWidget {
  const GroupOfSectionCards({super.key, required this.sections, required this.thingsToDisplay, required this.onUpdate, required this.sectionType});

  final Set<SectionFS> sections;
  final Set<ThingFS> thingsToDisplay;
  final Future<void> Function({required Set<SectionFS> newSections}) onUpdate;
  final SectionType sectionType;

  @override
  Widget build(BuildContext context) {

    List<List<SectionFS>> splitSections = getSplitSections();

    return Column(
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: splitSections.map((List<SectionFS> sections) {
              return OutlinedCard(
                child: Row(
                  children: sections.map((SectionFS section) {
                    return SectionCard(
                      section: section,
                      thingsToDisplay: thingsToDisplay,
                      onUpdate: (SectionFS newSection) async {
                        Set<SectionFS> newSections = Set.from(this.sections);
                        newSections.remove(section);
                        newSections.add(newSection);
                        await onUpdate(newSections: newSections);
                      },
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

  List<List<SectionFS>> getSplitSections() {
    List<List<SectionFS>> splitSections = [];

    List<SectionFS> sortedSections = List.from(sections.where((element) => element.type == sectionType));
    // Put inside the splitSections set a list with all the sections that have the same sectionOf
    for (var section in sortedSections) {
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
    return splitSections;
  }

}
