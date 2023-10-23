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

class _CalendarState extends State<Calendar> with AutomaticKeepAliveClientMixin<Calendar> {
  List<CalendarBlock> entries = [];
  bool loading = false;

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    // It is mandatory to call this method top be able to use AutomaticKeepAliveClientMixin to keep the state of the widget between tabs
    super.build(context);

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
                onPressed: loading
                    ? null
                    : () async {
                        setState(() => loading = true);
                        CalendarSchedule.getEntries().then((value) {
                          setState(() {
                            entries = value ?? [];
                            loading = false;
                          });
                        });
                      },
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text("Refresh"),
                    if (loading) const Gap.horizontal(),
                    if (loading) const LoadingSpinnerIndicator(small: true),
                  ],
                ),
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
