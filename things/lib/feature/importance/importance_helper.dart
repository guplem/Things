import "package:flutter/material.dart";
import "package:things/l10n/wrapper.dart";

String getImportanceText(BuildContext context, double importance, {bool femenine = true}) {
  if (importance == 0) {
    return localizedText(context).optional(1);
  } else if (importance == 1) {
    return femenine ? localizedText(context).criticalFem(1) : localizedText(context).criticalMasc(1);
  } else {
    return femenine ? localizedText(context).mandatoryFem(1) : localizedText(context).mandatoryMasc(1);
  }
}

String getImportanceExplanation(BuildContext context, double importance) {
  if (importance == 0) {
    return localizedText(context).optionalExplanation;
  } else if (importance == 1) {
    return localizedText(context).criticalExplanation;
  } else {
    return localizedText(context).mandatoryExplanation;
  }
}