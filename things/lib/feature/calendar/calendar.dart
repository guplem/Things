import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "package:things/feature/calendar/things_block/calendar_block_model.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/feature/calendar/calendar_schedule.dart";
import "package:things/feature/calendar/things_block/calendar_block_widget.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/router/app_router.gr.dart";
import "package:things/theme/theme_custom.dart";

class Calendar extends StatefulWidget {
  const Calendar({super.key, this.highlightedThings});

  final List<ThingFS>? highlightedThings;

  @override
  State<Calendar> createState() => _CalendarState();
}

class _CalendarState extends State<Calendar> {
  List<CalendarBlock> entries = [];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: ThemeCustom.paddingStandard,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              OutlinedButton(
                onPressed: () {
                  CalendarSchedule.getEntries().then((value) {
                    setState(() => entries = value ?? []);
                  });
                },
                child: const Text("Refresh"),
              ),
              const Gap.horizontal(),
              ElevatedButton(
                onPressed: () {
                  context.router.navigate(const CalendarConfigurationRoute());
                },
                child: const Text("Set schedule"),
              ),
            ],
          ),
        ),
        Flexible(
          child: PageView.builder(
            itemCount: entries.length,
            itemBuilder: (BuildContext context, int index) {
              return SingleChildScrollView(
                child: CalendarBlockWidget(
                  block: entries[index],
                  highlightedThings: widget.highlightedThings?.where((element) => entries[index].things.contains(element)).toList(),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
