import "package:flutter/material.dart";
import "package:intl/intl.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/module/completion/completion_helper.dart";
import "package:things/module/duration/duration_helper.dart";
import "package:things/module/importance/importance_helper.dart";
import "package:things/theme/app_icons.dart";
import "package:things/theme/theme_custom.dart";

class ThingPropertyChip extends StatelessWidget {
  ThingPropertyChip.importance({super.key, required double importance, required BuildContext context}) {
    icon = getImportanceIcon(importance);
    text = getImportanceLabel(context, importance) + (!isExpectedImportanceValue(importance) ? " ($importance)" : "");
    color = isExpectedImportanceValue(importance) ? null : ThemeCustom.colorScheme(context).errorContainer;
    tooltip = getImportanceExplanation(context, importance);
  }

  ThingPropertyChip.duration({super.key, required Duration durationMin, required Duration durationMax, required BuildContext context}) {
    icon = AppIcons.duration;
    text = getDurationText(context, durationMin, durationMax);
    color = null;
    tooltip = null;
  }

  ThingPropertyChip.blocked({super.key, required BuildContext context, required String this.tooltip}) {
    icon = AppIcons.timeEstimate;
    text = localizedText(context).blocked;
    color = null;
  }

  ThingPropertyChip.deadline({super.key, required DateTime deadline}) {
    icon = AppIcons.calendarDate;
    text = DateFormat.yMMMMd().add_Hm().format(deadline.toLocal());
    color = null;
    tooltip = null;
  }

  ThingPropertyChip.completionStatus({super.key, required BuildContext context, required int status}) {
    icon = getCompletionStatusIcon(status);
    text = getCompletionStatusText(context, status);
    color = null;
    tooltip = getCompletionStatusTooltip(context, status);
  }

  late final IconData icon;
  late final String text;
  late final String? tooltip;
  late final Color? color;

  @override
  Widget build(BuildContext context) {
    return RawChip(
      tapEnabled: false,
      tooltip: tooltip,
      avatar: Icon(icon, color: ThemeCustom.colorScheme(context).onSecondaryContainer),
      label: Text(text),
      onSelected: (_) {},
      backgroundColor: color ?? Theme.of(context).colorScheme.secondaryContainer,
      side: const BorderSide(color: Colors.transparent),
    );
  }
}
