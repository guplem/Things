import "package:flutter/material.dart";
import "package:intl/intl.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/global/widgets/data_widget.dart";
import "package:things/global/widgets/heatmap/heatmap.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/module/completion/completion_editor.dart";
import "package:things/theme/theme_custom.dart";

class CompletionCalendarEditor extends DataWidget<List<DateTime>?, List<DateTime>> {
  const CompletionCalendarEditor({super.key, required super.initialValue, required super.onUpdate});

  @override
  State<CompletionCalendarEditor> createState() => _CompletionCalendarEditorState();
}

class _CompletionCalendarEditorState extends State<CompletionCalendarEditor> {
  late List<DateTime> completionDates;
  bool _hasUserEdited = false;

  /// Cached map of completion times per day to avoid recomputation on every build
  Map<DateTime, int> _cachedCompletionTimesPerDay = const {};

  @override
  void initState() {
    super.initState();
    completionDates = [...widget.initialValue ?? []];
    _updateCachedCompletionTimes();
  }

  @override
  void didUpdateWidget(covariant CompletionCalendarEditor oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Only update if user hasn't edited and the initial value changed
    if (!_hasUserEdited && oldWidget.initialValue != widget.initialValue) {
      completionDates = [...widget.initialValue ?? []];
      _updateCachedCompletionTimes();
    }
  }

  /// Updates the cached completion times map when completionDates changes
  void _updateCachedCompletionTimes() {
    _cachedCompletionTimesPerDay = _computeCompletionTimesPerDay(completionDates);
  }

  /// Computes a map of completion counts per day from a list of dates
  Map<DateTime, int> _computeCompletionTimesPerDay(List<DateTime>? dates) {
    if (dates == null || dates.isEmpty) return const {};

    final Map<DateTime, int> result = {};
    for (final DateTime date in dates) {
      final DateTime dayOnly = DateTime(date.year, date.month, date.day);
      result[dayOnly] = (result[dayOnly] ?? 0) + 1;
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: HeatMap(
        color: ThemeCustom.colorScheme(context).primaryContainer,
        datasets: _cachedCompletionTimesPerDay,
        startDate: completionDates.isNotEmpty ? completionDates.firstOrNull : null,
        endDate: DateTime.now(),
        defaultColor: Colors.transparent,
        textColor: ThemeCustom.colorScheme(context).onSurface,
        borderRadius: ThemeCustom.borderRadiusStandardValue,
        scrollable: true,
        showText: true,
        onClick: (DateTime selectedDate) {
          DataWidget.inPopup(
            context,
            title: localizedText(context).completionsOf(DateFormat.yMMMMd().format(selectedDate)),
            editor: (BuildContext dialogContext) => CompletionEditor(
              selectedDate: selectedDate,
              initialValue: completionDates.where((DateTime element) => element.isSameDay(selectedDate)).toList(),
              onUpdate: (List<DateTime> newValue) {
                setState(() {
                  completionDates.removeWhere((element) => element.isSameDay(selectedDate));
                  completionDates.addAll(newValue);
                  completionDates.sort();
                  _hasUserEdited = true;
                  _updateCachedCompletionTimes();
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
