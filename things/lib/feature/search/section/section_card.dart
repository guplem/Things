import "package:flutter/material.dart";
import "package:things/feature/search/section/model/section_fs.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/flutter_essentials/widgets/cards/custom_card.dart";
import "package:things/theme/theme_custom.dart";

class SectionCard extends StatelessWidget {
  SectionCard({super.key, required this.section, required Set<ThingFS> thingsToDisplay, required this.onUpdate}) {
    // section.getMatching(allThings).then(((Set<ThingFS>, int) value) {
    //   sectionCount = value.$2;
    // });
  }

  final SectionFS section;
  final Future<void> Function(SectionFS newSection)? onUpdate;
  final int sectionCount = -1;

  bool get canBeToggled => section.type != SectionType.stat ;

  @override
  Widget build(BuildContext context) {
    return CustomCard(
      elevation: canBeToggled && section.enabled ? 2 : 0,
      color: !canBeToggled ? ThemeCustom.colorScheme(context).secondaryContainer : null,
      onTap: onUpdate != null && canBeToggled ? (() async => await onUpdate!(section.copyWith(enabled: !section.enabled))) : null,
      child: Column(
        children: [
          Text(section.name),
          Text(sectionCount.toString()),
        ],
      ),
    );
  }
}
