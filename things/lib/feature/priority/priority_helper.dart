import "package:flutter/material.dart";
import "package:things/l10n/wrapper.dart";

class PriorityHelper {
  static String getPriorityText(BuildContext context, double priority, {bool femenine = true}) {
    if (priority == 0) {
      return localizedText(context).optional(1);
    } else if (priority == 1) {
      return localizedText(context).urgent(1);
    } else {
      return femenine ? localizedText(context).mandatoryFem(1) : localizedText(context).mandatoryMasc(1);
    }
  }
}