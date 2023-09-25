import "package:flutter/material.dart";
import "package:things/feature/search/section/model/section_fs.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/flutter_essentials/widgets/cards/custom_card.dart";
import "package:things/theme/theme_custom.dart";

class SectionCard extends StatelessWidget {
  SectionCard({super.key, required this.section, required allThings, required this.onUpdate}) {
    sectionedThings = section.getMatching(allThings).$1;
    sectionCount = section.getMatching(allThings).$2;
  }

  final SectionFS section;
  late final int sectionCount;
  late final Set<ThingFS> sectionedThings;
  final void Function(SectionFS newSection)? onUpdate;
  bool get canBeToggled => section.type != SectionType.stat ;

  @override
  Widget build(BuildContext context) {
    return CustomCard(
      elevation: canBeToggled && section.enabled? 2 : 0,
      color: !canBeToggled ? ThemeCustom.colorScheme(context).secondaryContainer : null,
      onTap: onUpdate != null && canBeToggled? (() => onUpdate!(section.copyWith(enabled: !section.enabled))) : null,
      child: Column(
        children: [
          Text(section.name),
          Text(sectionCount.toString()),
        ],
      ),
    );
  }
}
