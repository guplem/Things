import "package:flutter/material.dart";
import "package:things/l10n/wrapper.dart";

class PriorityHelper {
  static String getPriorityText(BuildContext context, double priority) {
    if (priority == 0) {
      return localizedText(context).optionalThings(1);
    } else if (priority == 1) {
      return localizedText(context).urgentThings(1);
    } else {
      return localizedText(context).mandatoryThings(1);
    }
  }
}