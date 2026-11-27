import "package:cloud_firestore/cloud_firestore.dart";
import "package:dart_mappable/dart_mappable.dart";
import "package:firebase_core/firebase_core.dart";
import "package:firebase_ui_auth/firebase_ui_auth.dart";
import "package:firebase_ui_oauth_google/firebase_ui_oauth_google.dart";
import "package:flutter/foundation.dart";
import "package:flutter/material.dart";
import "package:flutter_localizations/flutter_localizations.dart";
import "package:provider/provider.dart";
import "package:statsfl/statsfl.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/global/app_config.dart";
import "package:things/global/firebase_options.dart";
import "package:things/global/firebase_project_check.dart";
import "package:things/global/languages_values.dart";
import "package:things/l10n/app_localizations.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/module/auth/logged_user_service.dart";
import "package:things/module/instance/instance_not_configured_app.dart";
import "package:things/module/user/data/user_fs.dart";
import "package:things/router/app_router.dart";
import "package:things/theme/theme_custom.dart";
import "package:things/theme/theme_dynamic.dart";
import "package:universal_io/io.dart";

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Configure custom mappers:
  MapperContainer.globals.use(const TimeOfDayMapper());
  MapperContainer.globals.use(const DurationMapper());

  // Configure firebase, but only for the project this build expects: firebase_options.dart is committed
  // with one instance's project, and a fork that has not replaced it must not use that instance's data.
  final FirebaseOptions firebaseOptions = DefaultFirebaseOptions.currentPlatform;
  final FirebaseProjectCheckResult projectCheck = FirebaseProjectCheck.evaluate(
    configuredProjectId: AppConfig.firebaseProjectId,
    generatedProjectId: firebaseOptions.projectId,
  );
  if (projectCheck != FirebaseProjectCheckResult.ok) {
    runApp(
      InstanceNotConfiguredApp(result: projectCheck, configuredProjectId: AppConfig.firebaseProjectId, generatedProjectId: firebaseOptions.projectId),
    );
    return;
  }
  await Firebase.initializeApp(options: firebaseOptions);

  FirebaseFirestore.instance.settings = const Settings(
    cacheSizeBytes: Settings
        .CACHE_SIZE_UNLIMITED, // The default value is 40 MB. The threshold must be set to at least 1 MB, and can be set to Settings.CACHE_SIZE_UNLIMITED to disable garbage collection.
    // As suggested here https://github.com/firebase/flutterfire/issues/13290#issuecomment-2616612968 we should enable persistence like this even on web, (ignoring the documentation that usggests using `FirebaseFirestore.instance.enablePersistence()`):
    persistenceEnabled: true,
  );
  final List<AuthProvider> authProviders = <AuthProvider>[
    EmailAuthProvider(),
    // UniversalEmailSignInProvider(), // Used to allow sign in to the same account even if the user has never signed in with that provider before. Like if they don't remember it. However, it is causing issue sin the profile screen (settings)
    if (AppConfig.googleOAuthClientId != null) GoogleProvider(clientId: AppConfig.googleOAuthClientId!),
  ];
  FirebaseUIAuth.configureProviders(authProviders);

  runApp(StatsFl(isEnabled: kDebugMode || kProfileMode, align: Alignment.bottomLeft, child: const MyApp()));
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

    ThemeDynamic.instance.addListener(() {
      setState(() {
        themeData = ThemeDynamic.instance.lastTheme;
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
    Debug.logUpdate(systemLocale, signature: "🗣️ Language Set", maxStackTraceRows: 0);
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
        supportedLocales: const [Locale(english), Locale(spanish)],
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
        },
      ),
    );
  }
}
