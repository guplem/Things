import "package:flutter/material.dart";
import "package:things/feature/thing/data/thing_fs.dart";
import "package:things/l10n/wrapper.dart";

Map<DateTime, int>? getCompletionTimesPerDay(List<DateTime>? dates) {
  if (dates == null) return null;
  Map<DateTime, int>? items = {};
  for (DateTime date in dates) {
    DateTime dateWithoutTime = DateTime(date.year, date.month, date.day);
    items.update(dateWithoutTime, (value) => value + 1, ifAbsent: () => 1);
  }
  return items.isNotEmpty ? items : null;
}

String getCompletionStatusText(BuildContext context, int status) {
  switch (status) {
    case 0:
      return localizedText(context).notStarted;
    case 1:
      return localizedText(context).ongoing;
    case 2:
      return localizedText(context).temporallyFinished;
    case 3:
      return localizedText(context).fullyFinished;
    default:
      return localizedText(context).error;
  }
}

String getCompletionStatusTooltip(BuildContext context, int status) {
  switch (status) {
    case 0:
      return localizedText(context).notStartedExplanation;
    case 1:
      return localizedText(context).ongoingExplanation;
    case 2:
      return localizedText(context).temporallyFinishedExplanation;
    case 3:
      return localizedText(context).fullyFinishedExplanation;
    default:
      return localizedText(context).error;
  }
}

IconData getCompletionStatusIcon(int status) {
  switch (status) {
    case 0:
      return Icons.play_arrow_rounded;
    case 1:
      return Icons.play_circle_fill_rounded;
    case 2:
      return Icons.hourglass_bottom_rounded;
    case 3:
      return Icons.check_circle_rounded;
    default:
      return Icons.error_rounded;
  }
}

int getCompletionStatus(ThingFS thing) {
  if (thing.notStarted()) return 0;
  if (thing.ongoing()) return 1;
  if (thing.temporallyFinished()) return 2;
  if (thing.fullyFinished()) return 3;
  return -1;
}
