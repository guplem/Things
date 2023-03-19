import 'package:flutter/material.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

// COMMAND TO GENERATE THE LOCALIZATION CODE:
// flutter gen-l10n

AppLocalizations localizedText(BuildContext context) {
  return AppLocalizations.of(context);
}

String currentLanguage(BuildContext context/*, {bool updateProviderIfMismatch = true}*/) {
  String usedLanguage = Localizations.localeOf(context).languageCode;
  // String? providerLanguage = AppProvider.language;
  // if (providerLanguage != null && providerLanguage != usedLanguage) {
  //   Debug.logWarning("Language mismatch: $providerLanguage != $usedLanguage");
  //   if (updateProviderIfMismatch) getProvider<AppProvider>(context, listen: false).setLanguage(usedLanguage);
  // }
  return usedLanguage;
}

// Not really in use, but could be useful in the future
String? currentCountryOfLanguage(BuildContext context) {
  return Localizations.localeOf(context).countryCode;
}
