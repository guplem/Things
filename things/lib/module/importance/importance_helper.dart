import "package:flutter/material.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/theme/app_icons.dart";

String getImportanceLabel(BuildContext context, double importance, {bool feminine = true, bool singular = true}) {
  if (importance < 0.25) {
    return feminine ? localizedText(context).importanceNoneFem(singular ? 1 : 2) : localizedText(context).importanceNoneMasc(singular ? 1 : 2);
  } else if (importance < 0.5) {
    return feminine ? localizedText(context).importanceMinFem(singular ? 1 : 2) : localizedText(context).importanceMinMasc(singular ? 1 : 2);
  } else if (importance < 0.75) {
    return feminine ? localizedText(context).importanceMidFem(singular ? 1 : 2) : localizedText(context).importanceMidMasc(singular ? 1 : 2);
  } else {
    return feminine ? localizedText(context).importanceMaxFem(singular ? 1 : 2) : localizedText(context).importanceMaxMasc(singular ? 1 : 2);
  }
}

String getImportanceExplanation(BuildContext context, double importance) {
  if (importance < 0.25) {
    return localizedText(context).importanceNoneExplanation;
  } else if (importance < 0.5) {
    return localizedText(context).importanceMinExplanation;
  } else if (importance < 0.75) {
    return localizedText(context).importanceMidExplanation;
  } else {
    return localizedText(context).importanceMaxExplanation;
  }
}

IconData getImportanceIcon(double importance) {
  if (importance < 0.25) {
    return AppIcons.importanceLow;
  } else if (importance < 0.5) {
    return AppIcons.importanceMedium;
  } else if (importance < 0.75) {
    return AppIcons.importanceHigh;
  } else {
    return AppIcons.importanceCritical;
  }
}

bool isExpectedImportanceValue(double value) {
  int roundedValue = (value * 100).truncate();
  return roundedValue == 0 || roundedValue == 33 || roundedValue == 66 || roundedValue == 100;
}
