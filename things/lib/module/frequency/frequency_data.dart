import "package:flutter/material.dart";
import "package:things/l10n/wrapper.dart";
import "package:things_core/things_core.dart";

// The model lives in the pure-Dart core package (see adr/0011). This file adds the app-only parts.
export "package:things_core/things_core.dart" show FrequencyData;

extension FrequencyDataApp on FrequencyData {
  String repetitionsUnitString(BuildContext context, {bool automaticPlurals = true}) {
    switch (repetitionsUnit) {
      case TimePeriod.minute:
        return localizedText(context).minute(automaticPlurals ? repetitions : 1);
      case TimePeriod.hour:
        return localizedText(context).hour(automaticPlurals ? repetitions : 1);
      case TimePeriod.day:
        return localizedText(context).day(automaticPlurals ? repetitions : 1);
      case TimePeriod.week:
        return localizedText(context).week(automaticPlurals ? repetitions : 1);
      case TimePeriod.month:
        return localizedText(context).month(automaticPlurals ? repetitions : 1);
      case TimePeriod.year:
        return localizedText(context).year(automaticPlurals ? repetitions : 1);
      case TimePeriod.total:
        return localizedText(context).total;
      case TimePeriod.anyTime:
        return localizedText(context).anyTime;
    }
  }

  String waitUnitString(BuildContext context, {bool automaticPlurals = true}) {
    switch (waitUnit) {
      case TimePeriod.minute:
        return localizedText(context).minute(automaticPlurals ? wait : 1);
      case TimePeriod.hour:
        return localizedText(context).hour(automaticPlurals ? wait : 1);
      case TimePeriod.day:
        return localizedText(context).day(automaticPlurals ? wait : 1);
      case TimePeriod.week:
        return localizedText(context).week(automaticPlurals ? wait : 1);
      case TimePeriod.month:
        return localizedText(context).month(automaticPlurals ? wait : 1);
      case TimePeriod.year:
        return localizedText(context).year(automaticPlurals ? wait : 1);
      case TimePeriod.total:
        return localizedText(context).total;
      case TimePeriod.anyTime:
        return localizedText(context).anyTime;
    }
  }
}
