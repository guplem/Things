import "package:flutter/material.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/feature/thing/thing_preview.dart";
import "package:things/feature/calendar/things_block/calendar_block_model.dart";

import "../../../flutter_essentials/library.dart";

class CalendarBlockWidget extends StatelessWidget {
  const CalendarBlockWidget({super.key, required this.block, this.highlightedThings});

  final CalendarBlock block;
  final List<ThingFS>? highlightedThings;

  @override
  Widget build(BuildContext context) {
    return Column(mainAxisSize: MainAxisSize.min, children: [
      Text(block.start.toString(), style: const TextStyle(fontSize: 20)),
      Text("Things: ${block.things.length}"),
      ...block.things.map((thing) {
        return CustomCard(child: Text(thing.nameFormatted));
        // return ThingPreview(thing: e);
      }),
    ]);
  }
}
