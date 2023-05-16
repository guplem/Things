import "package:flutter/material.dart";
import "package:things/l10n/wrapper.dart";

class DurationHelper {
  static String getDurationText(BuildContext context, Duration? minDuration, Duration? maxDuration, {bool short = false}) {
    if (minDuration == null && maxDuration == null) {
      return localizedText(context).noSomethingExist(localizedText(context).duration);
    } else if ((minDuration == null || minDuration.inMinutes == 0) && maxDuration != null) {
      return "${maxDuration.inMinutes} ${short?"'":localizedText(context).minuteShort(maxDuration.inMinutes)}";
    } else if (maxDuration == null && minDuration != null) {
      return "${localizedText(context).moreThan(minDuration.inMinutes)} ${short?"'":localizedText(context).minuteShort(minDuration.inMinutes)}";
    } else {
      return "${minDuration!.inMinutes} - ${maxDuration!.inMinutes} ${short?"'":localizedText(context).minuteShort(maxDuration.inMinutes)}";
    }
  }
}