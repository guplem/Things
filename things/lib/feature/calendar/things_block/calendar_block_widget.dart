import "package:flutter/material.dart";
import "package:intl/intl.dart";
import "package:things/feature/duration/duration_helper.dart";
import "package:things/feature/thing/data/thing_fs.dart";
import "package:things/feature/thing/data/thing_repository.dart";
import "package:things/feature/thing/thing_preview.dart";
import "package:things/feature/calendar/things_block/calendar_block_model.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/theme/theme_custom.dart";
import "package:uuid/uuid.dart";

class CalendarBlockWidget extends StatelessWidget {
  const CalendarBlockWidget({super.key, required this.block, this.highlightedThings, required this.onNext, required this.onPrevious});

  final CalendarBlock block;
  final Set<String>? highlightedThings;
  final Function()? onNext, onPrevious;

  @override
  Widget build(BuildContext context) {
    DateTime start = block.start;
    DateTime end = block.end;
    Duration duration = end.difference(start);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            IconButton(
              onPressed: onPrevious,
              icon: const Icon(Icons.arrow_back_ios_rounded),
            ),
            OutlinedCard(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Text(getDateText(date: start, context: context), style: const TextStyle(fontSize: 20)),
                  const Gap.vertical(),
                  Text("${DateFormat.Hm().format(start.toLocal())} - ${DateFormat.Hm().format(end.toLocal())} (${duration.inHours}h ${duration.inMinutes.remainder(60)}m)"),
                  // Text("Things: ${block.thingsSchedule.length}"),
                ],
              ),
            ),
            IconButton(
              onPressed: onNext,
              icon: const Icon(Icons.arrow_forward_ios_rounded),
            ),
          ],
        ),
        ...block.thingsSchedule.entries.map((MapEntry<DateTime, ThingFS> entry) {
          if (entry.value.id == null) return const SizedBox();
          return Padding(
            padding: const EdgeInsets.only(bottom: ThemeCustom.spaceVertical),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                ValueListenableBuilder<ThingFS?>(
                    valueListenable: ThingRepository().get([entry.value.id!]).first,
                    builder: (context, thing, child) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Gap.horizontal(),
                          Text(DateFormat.Hm().format(entry.key.toLocal())),
                          const Gap.horizontal(),
                          Text("(${getDurationText(context, thing?.durationMin, thing?.durationMax)})"),
                        ],
                      );
                    }),
                ThingPreview(key: ValueKey(entry.value.id ?? const Uuid().v4()), thingId: entry.value.id!, lightweight: true, highlighted: highlightedThings?.contains(entry.value.id) ?? false),
              ],
            ),
          );
        }),
      ],
    );
  }

  String getDateText({required DateTime date, required BuildContext context}) {
    // If it is today, return today, if it is tomorrow, return tomorrow. Otherwise return formatted date

    DateTime now = DateTime.now();
    if (date.isSameDay(now)) return localizedText(context).today;
    if (date.isSameDay(now.add(const Duration(days: 1)))) return localizedText(context).tomorrow;
    return DateFormat.MMMMd().format(date.toLocal());
  }
}
