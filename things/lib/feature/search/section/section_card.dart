import "package:flutter/material.dart";
import "package:intl/intl.dart";
import "package:things/feature/search/section/model/section_fs.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/flutter_essentials/widgets/cards/custom_card.dart";
import "package:things/theme/theme_custom.dart";

class SectionCard extends StatefulWidget {
  const SectionCard({super.key, required this.section, required this.displayedThings, required this.onUpdate});

  final SectionFS section;
  final Future<void> Function(SectionFS newSection)? onUpdate;
  final Set<ThingFS> displayedThings;

  @override
  State<SectionCard> createState() => _SectionCardState();
}

class _SectionCardState extends State<SectionCard> {
  bool get canBeToggled => widget.section.type != SectionType.stat ;
  String sectionCount = "";

  @override
  void initState() {
    super.initState();

    // TODO: No puede estar en initState porque no se llama al reconstruirse el widget. Debe ejecutarse cuando se actualiza "displayedThings"
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      widget.section.getMatching(thingsToMatch: widget.displayedThings).then(((Set<ThingFS>, int) value) {
        setState(() {
          //NumberFormat formatter = NumberFormat("###,###,###.000");
          //sectionCount = formatter.format(value.$2.toString());
          sectionCount = value.$2.toString();
        });
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return CustomCard(
      elevation: canBeToggled && widget.section.enabled ? 2 : 0,
      color: !canBeToggled ? ThemeCustom.colorScheme(context).secondaryContainer : null,
      onTap: widget.onUpdate != null && canBeToggled ? (() async => await widget.onUpdate!(widget.section.copyWith(enabled: !widget.section.enabled))) : null,
      child: Column(
        children: [
          Text(widget.section.name),
          Text(sectionCount.toString()),
        ],
      ),
    );
  }
}
