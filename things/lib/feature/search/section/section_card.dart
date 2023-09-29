import "package:flutter/material.dart";
import "package:things/feature/search/section/model/section_fs.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/theme/theme_custom.dart";
import "package:things/feature/search/search_provider.dart";

class SectionCard extends StatelessWidget {
  const SectionCard({super.key, required this.sectionId});

  final String sectionId;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<SectionFS>(
        valueListenable: getProvider<SearchProvider>(context, listen: true).getSectionListenable(sectionId: sectionId),
        builder: (BuildContext context, SectionFS section, Widget? child) {
          return CustomCard(
            elevation: section.canBeToggledOnAndOff && section.enabled ? 2 : 0,
            color: !section.canBeToggledOnAndOff ? ThemeCustom.colorScheme(context).secondaryContainer : null,
            onTap: section.canBeToggledOnAndOff ? () => getProvider<SearchProvider>(context, listen: false, suppressSingletonWarning: true).switchEnabled(section) : null,
            child: Column(
              children: [
                Text(section.name),
                Text(section.displayedNumber.toString()),
              ],
            ),
          );
        });
  }
}
