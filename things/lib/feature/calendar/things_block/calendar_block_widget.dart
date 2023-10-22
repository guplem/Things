import "package:flutter/material.dart";
import "package:intl/intl.dart";
import "package:things/feature/duration/duration_helper.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/feature/thing/thing_preview.dart";
import "package:things/feature/calendar/things_block/calendar_block_model.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/theme/theme_custom.dart";

class CalendarBlockWidget extends StatelessWidget {
  const CalendarBlockWidget({super.key, required this.block, this.highlightedThings});

  final CalendarBlock block;
  final List<ThingFS>? highlightedThings;

  @override
  Widget build(BuildContext context) {
    DateTime start = block.start;
    DateTime end = block.end;
    Duration duration = end.difference(start);

    return Column(mainAxisSize: MainAxisSize.min, children: [
      Text(DateFormat.yMMMMd().format(start), style: const TextStyle(fontSize: 20) ),
      Text("${DateFormat.Hm().format(start)} - ${DateFormat.Hm().format(end)} (${duration.inHours}h ${duration.inMinutes.remainder(60)}m)"),
      Text("Things: ${block.thingsSchedule.length}"),
      ...block.thingsSchedule.entries.map((MapEntry<DateTime, ThingFS> entry) {
        return Padding(
          padding: const EdgeInsets.only(bottom: ThemeCustom.spaceVertical),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(DateFormat.Hm().format(entry.key)),
                  const Gap.horizontal(),
                  Text("(${getDurationText(context, entry.value.durationMin, entry.value.durationMax)})"),
                ],
              ),
              ThingPreview(thing: entry.value, lightweight: true),
            ],
          ),
        );
      }),
    ]);
  }
}
