import "package:flutter/material.dart";

// Modified version from flutter_heatmap_calendar package

/// A high-performance heatmap calendar widget.
///
/// Uses CustomPaint for efficient rendering instead of hundreds of Container widgets.
/// Pre-computes and caches dates and color values for optimal performance.
class HeatMap extends StatefulWidget {
  /// The start date of the heatmap.
  /// Default value is 1 year before [endDate].
  final DateTime? startDate;

  /// The end date of the heatmap.
  /// Default value is [DateTime.now].
  final DateTime? endDate;

  /// The datasets which fill blocks based on their value.
  /// Keys should be dates (time component is ignored), values are the count/intensity.
  final Map<DateTime, int>? datasets;

  /// The default background color of every block.
  final Color? defaultColor;

  /// The text color for day numbers.
  final Color? textColor;

  /// The size (width and height) of every block.
  final double size;

  /// The font size for day numbers.
  final double? fontSize;

  /// The base color for the heatmap. Opacity varies based on value.
  final Color color;

  /// Function called when a block is clicked.
  final void Function(DateTime)? onClick;

  /// The margin between blocks.
  final EdgeInsets margin;

  /// The border radius of every block.
  final double borderRadius;

  /// Whether to show day numbers in blocks.
  final bool showText;

  /// Whether the heatmap is horizontally scrollable.
  final bool scrollable;

  /// Whether to show week day labels on the left.
  final bool showWeekLabels;

  /// Whether to show month labels on top.
  final bool showMonthLabels;

  const HeatMap({
    super.key,
    required this.color,
    this.startDate,
    this.endDate,
    this.datasets,
    this.defaultColor,
    this.textColor,
    this.size = 20,
    this.fontSize,
    this.onClick,
    this.margin = const EdgeInsets.all(2),
    this.borderRadius = 5,
    this.showText = false,
    this.scrollable = false,
    this.showWeekLabels = true,
    this.showMonthLabels = true,
  });

  @override
  State<HeatMap> createState() => _HeatMapState();
}

class _HeatMapState extends State<HeatMap> {
  /// Cached normalized datasets with date-only keys
  late Map<DateTime, int> _normalizedDatasets;

  /// Cached max value for opacity calculations
  late int _maxValue;

  /// Cached start and end dates
  late DateTime _effectiveStartDate;
  late DateTime _effectiveEndDate;

  /// Cached list of week data for efficient rendering
  late List<_WeekData> _weeks;

  @override
  void initState() {
    super.initState();
    _computeCachedData();
  }

  @override
  void didUpdateWidget(covariant HeatMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.datasets != oldWidget.datasets ||
        widget.startDate != oldWidget.startDate ||
        widget.endDate != oldWidget.endDate ||
        widget.color != oldWidget.color) {
      _computeCachedData();
    }
  }

  void _computeCachedData() {
    _effectiveEndDate = widget.endDate ?? DateTime.now();
    _effectiveStartDate = widget.startDate ?? _oneYearBefore(_effectiveEndDate);

    _normalizedDatasets = _normalizeDatasets(widget.datasets);
    _maxValue = _computeMaxValue(_normalizedDatasets);
    _weeks = _computeWeeks();
  }

  static DateTime _oneYearBefore(DateTime date) => DateTime(date.year - 1, date.month, date.day);

  Map<DateTime, int> _normalizeDatasets(Map<DateTime, int>? datasets) {
    if (datasets == null || datasets.isEmpty) return const {};

    final Map<DateTime, int> normalized = {};
    for (final MapEntry<DateTime, int> entry in datasets.entries) {
      final DateTime dateOnly = DateTime(entry.key.year, entry.key.month, entry.key.day);
      normalized[dateOnly] = entry.value;
    }
    return normalized;
  }

  int _computeMaxValue(Map<DateTime, int> datasets) {
    if (datasets.isEmpty) return 1;
    int maxVal = 0;
    for (final int value in datasets.values) {
      if (value > maxVal) maxVal = value;
    }
    return maxVal == 0 ? 1 : maxVal;
  }

  List<_WeekData> _computeWeeks() {
    final List<_WeekData> weeks = [];
    final int dateDiff = _effectiveEndDate.difference(_effectiveStartDate).inDays;

    // Start from the beginning of the week containing startDate
    int dayOffset = -(_effectiveStartDate.weekday % 7);

    while (dayOffset <= dateDiff) {
      final DateTime weekStart = _effectiveStartDate.add(Duration(days: dayOffset));
      final List<_DayData> days = [];

      for (int d = 0; d < 7; d++) {
        final DateTime dayDate = weekStart.add(Duration(days: d));

        if (dayDate.isBefore(_effectiveStartDate) || dayDate.isAfter(_effectiveEndDate)) {
          days.add(_DayData(date: dayDate, value: null, isVisible: false));
        } else {
          final DateTime dateKey = DateTime(dayDate.year, dayDate.month, dayDate.day);
          final int? value = _normalizedDatasets[dateKey];
          days.add(_DayData(date: dayDate, value: value, isVisible: true));
        }
      }

      weeks.add(_WeekData(startDate: weekStart, days: days, month: weekStart.month));
      dayOffset += 7;
    }

    return weeks;
  }

  Color? _getColorForValue(int? value) {
    if (value == null) return null;
    final double opacity = value / _maxValue;
    return widget.color.withValues(alpha: opacity.clamp(0.0, 1.0));
  }

  @override
  Widget build(BuildContext context) {
    final double cellTotalSize = widget.size + widget.margin.horizontal;

    final Widget content = _buildHeatMapContent(cellTotalSize);

    return widget.scrollable ? SingleChildScrollView(reverse: true, scrollDirection: Axis.horizontal, child: content) : content;
  }

  Widget _buildHeatMapContent(double cellTotalSize) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.showWeekLabels) _buildWeekLabels(),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [if (widget.showMonthLabels) _buildMonthLabels(cellTotalSize), _buildHeatMapGrid(cellTotalSize)],
        ),
      ],
    );
  }

  Widget _buildWeekLabels() {
    const List<String> weekLabels = ["", "Sun", "Mon", "Tue", "Wed", "Thu", "Fri", "Sat"];
    final double fontSize = widget.fontSize ?? 12;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.showMonthLabels) SizedBox(height: widget.size),
        for (int i = 1; i <= 7; i++)
          Container(
            height: widget.size,
            margin: widget.margin,
            alignment: Alignment.centerLeft,
            child: Text(
              weekLabels[i],
              style: TextStyle(fontSize: fontSize, color: widget.textColor),
            ),
          ),
      ],
    );
  }

  Widget _buildMonthLabels(double cellTotalSize) {
    const List<String> monthLabels = ["", "Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec"];
    final double fontSize = widget.fontSize ?? 12;

    // Build a list of widgets, one per week column
    final List<Widget> labelWidgets = [];

    for (int weekIndex = 0; weekIndex < _weeks.length; weekIndex++) {
      final int currentMonth = _weeks[weekIndex].month;

      // Check if this is the first week or if the month changed from previous week
      final bool isFirstWeekOfMonth = weekIndex == 0 || _weeks[weekIndex - 1].month != currentMonth;

      // Check if there's enough space (at least 2 weeks) before next month change
      int weeksUntilNextMonth = 1;
      for (int j = weekIndex + 1; j < _weeks.length && _weeks[j].month == currentMonth; j++) {
        weeksUntilNextMonth++;
      }

      if (isFirstWeekOfMonth && weeksUntilNextMonth >= 2) {
        labelWidgets.add(
          SizedBox(
            width: cellTotalSize,
            child: Text(
              monthLabels[currentMonth],
              style: TextStyle(fontSize: fontSize, color: widget.textColor),
            ),
          ),
        );
      } else {
        // Empty spacer for this week
        labelWidgets.add(SizedBox(width: cellTotalSize));
      }
    }

    return SizedBox(
      height: widget.size,
      child: Row(mainAxisSize: MainAxisSize.min, children: labelWidgets),
    );
  }

  Widget _buildHeatMapGrid(double cellTotalSize) {
    return SizedBox(
      width: _weeks.length * cellTotalSize,
      height: 7 * cellTotalSize,
      child: _HeatMapGrid(
        weeks: _weeks,
        cellSize: widget.size,
        cellMargin: widget.margin.left,
        borderRadius: widget.borderRadius,
        defaultColor: widget.defaultColor,
        textColor: widget.textColor,
        fontSize: widget.fontSize,
        showText: widget.showText,
        getColorForValue: _getColorForValue,
        onClick: widget.onClick,
      ),
    );
  }
}

class _DayData {
  final DateTime date;
  final int? value;
  final bool isVisible;

  const _DayData({required this.date, required this.value, required this.isVisible});
}

class _WeekData {
  final DateTime startDate;
  final List<_DayData> days;
  final int month;

  const _WeekData({required this.startDate, required this.days, required this.month});
}

class _HeatMapGrid extends StatelessWidget {
  final List<_WeekData> weeks;
  final double cellSize;
  final double cellMargin;
  final double borderRadius;
  final Color? defaultColor;
  final Color? textColor;
  final double? fontSize;
  final bool showText;
  final Color? Function(int?) getColorForValue;
  final void Function(DateTime)? onClick;

  const _HeatMapGrid({
    required this.weeks,
    required this.cellSize,
    required this.cellMargin,
    required this.borderRadius,
    required this.getColorForValue,
    this.defaultColor,
    this.textColor,
    this.fontSize,
    this.showText = false,
    this.onClick,
  });

  @override
  Widget build(BuildContext context) {
    final Widget painter = CustomPaint(
      painter: _HeatMapPainter(
        weeks: weeks,
        cellSize: cellSize,
        cellMargin: cellMargin,
        borderRadius: borderRadius,
        defaultColor: defaultColor ?? const Color(0xFFF8F9FA),
        textColor: textColor ?? const Color(0xFF8A8A8A),
        fontSize: fontSize ?? 10,
        showText: showText,
        getColorForValue: getColorForValue,
      ),
      size: Size(weeks.length * (cellSize + cellMargin * 2), 7 * (cellSize + cellMargin * 2)),
    );

    if (onClick == null) return painter;

    return GestureDetector(onTapUp: (TapUpDetails details) => _handleTap(details.localPosition), child: painter);
  }

  void _handleTap(Offset localPosition) {
    final double cellTotalSize = cellSize + cellMargin * 2;
    final int weekIndex = (localPosition.dx / cellTotalSize).floor();
    final int dayIndex = (localPosition.dy / cellTotalSize).floor();

    if (weekIndex >= 0 && weekIndex < weeks.length && dayIndex >= 0 && dayIndex < 7) {
      final _DayData day = weeks[weekIndex].days[dayIndex];
      if (day.isVisible) {
        onClick?.call(day.date);
      }
    }
  }
}

class _HeatMapPainter extends CustomPainter {
  final List<_WeekData> weeks;
  final double cellSize;
  final double cellMargin;
  final double borderRadius;
  final Color defaultColor;
  final Color textColor;
  final double fontSize;
  final bool showText;
  final Color? Function(int?) getColorForValue;

  _HeatMapPainter({
    required this.weeks,
    required this.cellSize,
    required this.cellMargin,
    required this.borderRadius,
    required this.defaultColor,
    required this.textColor,
    required this.fontSize,
    required this.showText,
    required this.getColorForValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double cellTotalSize = cellSize + cellMargin * 2;
    final Paint defaultPaint = Paint()..color = defaultColor;
    final TextPainter textPainter = TextPainter(
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.center,
      strutStyle: StrutStyle(fontSize: fontSize, forceStrutHeight: true),
    );

    for (int weekIndex = 0; weekIndex < weeks.length; weekIndex++) {
      final _WeekData week = weeks[weekIndex];
      final double x = weekIndex * cellTotalSize + cellMargin;

      for (int dayIndex = 0; dayIndex < week.days.length; dayIndex++) {
        final _DayData day = week.days[dayIndex];
        if (!day.isVisible) continue;

        final double y = dayIndex * cellTotalSize + cellMargin;
        final RRect cellRect = RRect.fromRectAndRadius(Rect.fromLTWH(x, y, cellSize, cellSize), Radius.circular(borderRadius));

        canvas.drawRRect(cellRect, defaultPaint);

        final Color? dataColor = getColorForValue(day.value);
        if (dataColor != null) {
          canvas.drawRRect(cellRect, Paint()..color = dataColor);
        }

        if (showText) {
          textPainter.text = TextSpan(
            text: day.date.day.toString(),
            style: TextStyle(color: textColor, fontSize: fontSize, height: 1.0),
          );
          textPainter.layout();
          // Center horizontally and vertically with slight downward adjustment for optical centering
          final double textX = x + (cellSize - textPainter.width) / 2;
          final double textY = y + (cellSize - textPainter.height) / 2 + (fontSize * 0.08);
          textPainter.paint(canvas, Offset(textX, textY));
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _HeatMapPainter oldDelegate) {
    return weeks != oldDelegate.weeks ||
        cellSize != oldDelegate.cellSize ||
        cellMargin != oldDelegate.cellMargin ||
        borderRadius != oldDelegate.borderRadius ||
        defaultColor != oldDelegate.defaultColor ||
        textColor != oldDelegate.textColor ||
        fontSize != oldDelegate.fontSize ||
        showText != oldDelegate.showText;
  }
}
