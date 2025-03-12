import "package:flutter/material.dart";
import "package:flutter_heatmap_calendar/flutter_heatmap_calendar.dart";
import "package:intl/intl.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/global/widgets/data_widget.dart";
import "package:things/feature/completion/completion_editor.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/theme/theme_custom.dart";

class CompletionCalendarEditor extends DataWidget<List<DateTime>?, List<DateTime>> {
  const CompletionCalendarEditor({
    super.key,
    required super.initialValue,
    required super.onUpdate,
  });

  @override
  State<CompletionCalendarEditor> createState() => _CompletionCalendarEditorState();
}

class _CompletionCalendarEditorState extends State<CompletionCalendarEditor> {
  late List<DateTime> completionDates;
  bool _hasUserEdited = false;

  @override
  void initState() {
    super.initState();
    completionDates = [...widget.initialValue ?? []];
  }

  @override
  void didUpdateWidget(covariant CompletionCalendarEditor oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Only update if user hasn't edited and the initial value changed
    if (!_hasUserEdited && oldWidget.initialValue != widget.initialValue) {
      completionDates = [...widget.initialValue ?? []];
    }
  }

  Map<DateTime, int> getCompletionTimesPerDay(List<DateTime>? dates) {
    if (dates == null || dates.isEmpty) return {};

    Map<DateTime, int> result = {};
    for (DateTime date in dates) {
      DateTime dayOnly = DateTime(date.year, date.month, date.day);
      result[dayOnly] = (result[dayOnly] ?? 0) + 1;
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: HeatMap(
        colorsets: {0: ThemeCustom.colorScheme(context).primaryContainer},
        datasets: getCompletionTimesPerDay(completionDates),
        startDate: completionDates.isNotEmpty ? completionDates.firstOrNull : null,
        endDate: DateTime.now(),
        defaultColor: Colors.transparent,
        colorMode: ColorMode.opacity,
        textColor: ThemeCustom.colorScheme(context).onSurface,
        borderRadius: ThemeCustom.borderRadiusStandardValue,
        scrollable: true,
        showText: true,
        showColorTip: false,
        onClick: (DateTime selectedDate) {
          DataWidget.inPopup(
            context,
            title: localizedText(context).completionsOf(DateFormat.yMMMMd().format(selectedDate)),
            editor: CompletionEditor(
              selectedDate: selectedDate,
              initialValue: completionDates.where((DateTime element) => element.isSameDay(selectedDate)).toList(),
              onUpdate: (List<DateTime> newValue) {
                setState(() {
                  completionDates.removeWhere((element) => element.isSameDay(selectedDate));
                  completionDates.addAll(newValue);
                  completionDates.sort();
                  _hasUserEdited = true;
                  widget.onUpdate(completionDates);
                });
              },
            ),
          );
        },
      ),
    );
  }
}
