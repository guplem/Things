import "package:flutter/material.dart";
import "package:things/feature/search/section/model/section_fs.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/flutter_essentials/widgets/cards/custom_card.dart";

class SectionCard extends StatelessWidget {
  SectionCard({super.key, required this.section, required allThings, required this.onUpdate}) {
    sectionedThings = section.getMatching(allThings).$1;
  }

  final SectionFS section;
  late final Set<ThingFS> sectionedThings;
  final void Function(SectionFS newFilter)? onUpdate;

  @override
  Widget build(BuildContext context) {
    return CustomCard(
      elevation: section.enabled ? 2 : 0,
      onTap: onUpdate != null ? (() => onUpdate!(section.copyWith(enabled: !section.enabled))) : null,
      child: Column(
        children: [
          Text(section.name),
          Text(sectionedThings.length.toString()),
        ],
      ),
    );
  }
}
