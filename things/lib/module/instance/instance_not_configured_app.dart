import "package:flutter/material.dart";
import "package:flutter_localizations/flutter_localizations.dart";
import "package:things/global/firebase_project_check.dart";
import "package:things/global/languages_values.dart";
import "package:things/l10n/app_localizations.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/theme/theme_custom.dart";

/// Replaces the whole app when `FirebaseProjectCheck` blocks the start.
/// It never touches Firebase, so it works before `Firebase.initializeApp`.
class InstanceNotConfiguredApp extends StatelessWidget {
  const InstanceNotConfiguredApp({super.key, required this.result, required this.configuredProjectId, required this.generatedProjectId});

  final FirebaseProjectCheckResult result;
  final String? configuredProjectId;
  final String generatedProjectId;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeCustom.defaultTheme,
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const <Locale>[Locale(english), Locale(spanish)],
      debugShowCheckedModeBanner: false,
      home: Builder(
        builder: (BuildContext context) {
          final String message = result == FirebaseProjectCheckResult.mismatch
              ? localizedText(context).instanceNotConfiguredProjectMismatch(configuredProjectId ?? "", generatedProjectId)
              : localizedText(context).instanceNotConfiguredMissingProjectId;
          return Scaffold(
            body: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 600),
                child: Padding(
                  padding: const EdgeInsets.all(ThemeCustom.spaceHorizontal),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(localizedText(context).instanceNotConfiguredTitle, style: ThemeCustom.textTheme(context).headlineSmall),
                      const SizedBox(height: ThemeCustom.spaceVertical),
                      SelectableText(message, style: ThemeCustom.textTheme(context).bodyLarge),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
