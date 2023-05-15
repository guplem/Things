import "package:flutter/material.dart";
import "package:things/l10n/wrapper.dart";

class PriorityHelper {
  static String getPriorityText(BuildContext context, double priority) {
    if (priority == 0) {
      return localizedText(context).optional;
    } else if (priority == 1) {
      return localizedText(context).urgent;
    } else {
      return localizedText(context).mandatory;
    }
  }
}