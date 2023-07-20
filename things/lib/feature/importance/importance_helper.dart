import "package:flutter/material.dart";
import "package:things/l10n/wrapper.dart";

String getImportanceText(BuildContext context, double priority, {bool femenine = true}) {
  if (priority == 0) {
    return localizedText(context).optional(1);
  } else if (priority == 1) {
    return femenine ? localizedText(context).criticalFem(1) : localizedText(context).criticalMasc(1);
  } else {
    return femenine ? localizedText(context).mandatoryFem(1) : localizedText(context).mandatoryMasc(1);
  }
}