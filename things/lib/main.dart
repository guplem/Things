import "package:flutter/foundation.dart";
import "package:statsfl/statsfl.dart";
import "package:things/feature/auth/logged_user_service.dart";
import "package:things/feature/user/data/user_fs.dart";
import "package:things/languages_values.dart";
import "package:universal_io/io.dart";
import "package:cloud_firestore/cloud_firestore.dart";
import "package:flutter/material.dart";
import "package:firebase_core/firebase_core.dart";
import "package:provider/provider.dart";
import "package:things/flutter_essentials/library.dart";
import "package:firebase_ui_auth/firebase_ui_auth.dart";
import "package:firebase_ui_oauth_google/firebase_ui_oauth_google.dart";
import "package:things/router/app_router.dart";
import "package:things/theme/theme_custom.dart";
import "package:things/theme/dynamic_theme.dart";
import "package:things/firebase_options.dart";
import "package:things/l10n/wrapper.dart";

// MAPPERS
import "package:dart_mappable/dart_mappable.dart";

// ignore: depend_on_referenced_packages
import "package:flutter_localizations/flutter_localizations.dart";
import "package:flutter_gen/gen_l10n/app_localizations.dart";

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Configure custom mappers:
  MapperContainer.globals.use(const TimeOfDayMapper());
  MapperContainer.globals.use(const DurationMapper());

  // Configure firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  try {
    // TODO: Remove this "warning ignore" after this has been resolved: https://github.com/firebase/flutterfire/issues/13290
    // ignore: deprecated_member_use // It says its deprecated, but the documentation suggests it is still needed...
    await FirebaseFirestore.instance.enablePersistence();
  } catch (e) {
    Debug.logWarning("Expected Error: ${e.toString()}", asAssertionInDevelopment: false);
  }
  FirebaseFirestore.instance.settings = const Settings(
    cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED, // The default value is 40 MB. The threshold must be set to at least 1 MB, and can be set to Settings.CACHE_SIZE_UNLIMITED to disable garbage collection.
    persistenceEnabled: true,
  );
  FirebaseUIAuth.configureProviders([
    EmailAuthProvider(),
    // UniversalEmailSignInProvider(), // Used to allow sign in to the same account even if the user has never signed in with that provider before. Like if they don't remember it. However, it is causing issue sin the profile screen (settings)
    GoogleProvider(clientId: "1090794595480-1mqnj0i0pebt8o4ecm73rknt47v5g2kd.apps.googleusercontent.com"),
  ]);

  Debug.log("log", maxStackTraceRows: 3);
  Debug.logStart("logStart");
  Debug.logSuccess("logSuccess");
  Debug.logUploaded("logUploaded");
  Debug.logDownloaded("logDownloaded");
  Debug.logUpdate("logUpdate");
  Debug.logDev("logDev");
  Debug.logWarning("logWarning", asAssertionInDevelopment: false);
  Debug.logWarningIf(true, "logWarningIf", asAssertionInDevelopment: false);
  Debug.logError("logError", asException: false);
  // Debug.logWarning("logWarning", asAssertionInDevelopment: true);
  // Debug.logWarningIf(true, "logWarningIf", asAssertionInDevelopment: true);
  // Debug.logError("logError", asException: true);

  runApp(
    StatsFl(
      isEnabled: kDebugMode,
      align: Alignment.bottomLeft,
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  ThemeData themeData = ThemeCustom.defaultTheme;
  String systemLocale = english;

  @override
  void initState() {
    super.initState();

    DynamicTheme.instance.addListener(() {
      setState(() {
        themeData = DynamicTheme.instance.lastTheme;
      });
    });

    // Get and set the current platform's locale
    try {
      systemLocale = Platform.localeName.split("_")[0];
      // Treat Catalan (ca), Galician (gl) and Basque (eu) as Spanish (es).
      if (systemLocale == catalan || systemLocale == galician || systemLocale == basque) {
        Debug.log("Detected system language = '$systemLocale'. Switching to '$spanish'.", signature: "💱 ", maxStackTraceRows: 0);
        systemLocale = spanish;
      }
    } catch (e) {
      systemLocale = english;
    }
    Debug.logUpdate("Language set = '$systemLocale'", signature: "🗣️ ", maxStackTraceRows: 0);
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Provider(create: (context) => SomeOtherClass()),
        // ChangeNotifierProvider(create: (context) => LoggedUserProvider()), // It was in the past, now it is using ValueNotifiers
        ChangeNotifierProvider(create: (context) => InternetConnectivityProvider()),
      ],
      child: MaterialApp.router(
          // ROUTER
          routerConfig: AppRouter().config(),
          //make sure you don't initiate your router inside of the build function if it is not singleton
          // THEME
          theme: themeData,
          themeMode: themeData.brightness == Brightness.light ? ThemeMode.light : ThemeMode.dark,
          // LOCALES SETUP
          locale: Locale.fromSubtags(languageCode: systemLocale),
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [
            Locale(english),
            Locale(spanish),
          ],
          // OTHER
          debugShowCheckedModeBanner: false,
          onGenerateTitle: (context) => localizedText(context).appName,
          builder: (context, child) {
            if (child == null) Debug.logError("The child is unexpectedly null", signature: "🚼 ");

            // Update the App every time the user changes, but keep the child so not everything is rebuilt
            return ValueListenableBuilder<UserFS?>(
              valueListenable: LoggedUserService().userNotifier, // Listen to changes in user
              child: child,
              builder: (BuildContext context, UserFS? user, Widget? child) {
                return MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                    // To set the time format to 24 hours: https://stackoverflow.com/a/52012115/7927429
                    alwaysUse24HourFormat: user?.use24hourFormat ?? false,
                  ),
                  child: child ?? const SizedBox(),
                );
              },
            );
          }),
    );
  }
}
