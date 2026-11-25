import "package:flutter/material.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/theme/app_icons.dart";
import "package:things_core/things_core.dart" show ImportanceLevel;

// The core's ImportanceLevel holds the four levels and their limits, so the app and the CLI name importance the same way.

String getImportanceLabel(BuildContext context, double importance, {bool feminine = true, bool singular = true}) {
  final int count = singular ? 1 : 2;
  switch (ImportanceLevel.of(importance)) {
    case ImportanceLevel.negligible:
      return feminine ? localizedText(context).importanceNoneFem(count) : localizedText(context).importanceNoneMasc(count);
    case ImportanceLevel.desirable:
      return feminine ? localizedText(context).importanceMinFem(count) : localizedText(context).importanceMinMasc(count);
    case ImportanceLevel.mandatory:
      return feminine ? localizedText(context).importanceMidFem(count) : localizedText(context).importanceMidMasc(count);
    case ImportanceLevel.critical:
      return feminine ? localizedText(context).importanceMaxFem(count) : localizedText(context).importanceMaxMasc(count);
  }
}

String getImportanceExplanation(BuildContext context, double importance) {
  switch (ImportanceLevel.of(importance)) {
    case ImportanceLevel.negligible:
      return localizedText(context).importanceNoneExplanation;
    case ImportanceLevel.desirable:
      return localizedText(context).importanceMinExplanation;
    case ImportanceLevel.mandatory:
      return localizedText(context).importanceMidExplanation;
    case ImportanceLevel.critical:
      return localizedText(context).importanceMaxExplanation;
  }
}

IconData getImportanceIcon(double importance) {
  switch (ImportanceLevel.of(importance)) {
    case ImportanceLevel.negligible:
      return AppIcons.importanceLow;
    case ImportanceLevel.desirable:
      return AppIcons.importanceMedium;
    case ImportanceLevel.mandatory:
      return AppIcons.importanceHigh;
    case ImportanceLevel.critical:
      return AppIcons.importanceCritical;
  }
}

bool isExpectedImportanceValue(double value) {
  int roundedValue = (value * 100).truncate();
  return roundedValue == 0 || roundedValue == 33 || roundedValue == 66 || roundedValue == 100;
}
