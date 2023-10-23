import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "package:things/feature/calendar/things_block/calendar_block_model.dart";
import "package:things/feature/calendar/calendar_schedule.dart";
import "package:things/feature/calendar/things_block/calendar_block_widget.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/router/app_router.gr.dart";
import "package:things/theme/theme_custom.dart";

class Calendar extends StatefulWidget {
  const Calendar({super.key, required this.highlightedThings});

  final Set<String> highlightedThings;

  @override
  State<Calendar> createState() => _CalendarState();
}

class _CalendarState extends State<Calendar> with AutomaticKeepAliveClientMixin<Calendar> {
  List<CalendarBlock> entries = [];
  bool loading = false;

  late PageController pageController;

  final Duration pageSwitchDuration = kThemeAnimationDuration * 2;
  final Curve pageSwitchCurve = Curves.easeInOut;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();

    if (entries.isEmpty) {
      loading = true;
      CalendarSchedule.getEntries().then((value) {
        setState(() {
          entries = value ?? [];
          loading = false;
        });
      });
    }

    pageController = PageController();
  }

  @override
  void dispose() {
    pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // It is mandatory to call this method top be able to use AutomaticKeepAliveClientMixin to keep the state of the widget between tabs
    super.build(context);

    return Column(
      children: [
        Padding(
          padding: ThemeCustom.paddingStandard,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.center,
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
                child: Text(localizedText(context).refresh),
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
        if (loading)
          Padding(
            padding: ThemeCustom.paddingStandard,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(localizedText(context).loading(localizedText(context).calendar)),
                const Gap.horizontal(),
                const LoadingSpinnerIndicator(small: true),
              ],
            ),
          ),
        if (loading) const Divider(),
        if (loading) const Gap.horizontal(),
        Flexible(
          child: PageView.builder(
            itemCount: entries.length,
            controller: pageController,
            itemBuilder: (BuildContext context, int index) {
              return SingleChildScrollView(
                child: CalendarBlockWidget(
                  block: entries[index],
                  highlightedThings: widget.highlightedThings.where((String element) => entries[index].things.map((e) => e.id).contains(element)).toSet(),
                  onNext: index >= entries.length-1 ? null : () {
                    pageController.nextPage(duration: pageSwitchDuration, curve: pageSwitchCurve);
                  },
                  onPrevious: index <= 0 ? null : () {
                    pageController.previousPage(duration: pageSwitchDuration, curve: pageSwitchCurve);
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
