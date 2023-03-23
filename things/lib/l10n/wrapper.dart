import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';
import 'package:things/utils/debug.dart';

// COMMAND TO GENERATE THE LOCALIZATION CODE:
// flutter gen-l10n

AppLocalizations localizedText(BuildContext context) {
  return AppLocalizations.of(context);
}

String currentLanguage(BuildContext context) {
  String usedLanguage = Localizations.localeOf(context).languageCode;
  return usedLanguage;
}

// Not really in use, but could be useful in the future
String? currentCountryOfLanguage(BuildContext context) {
  return Localizations.localeOf(context).countryCode;
}
