import 'dart:io';
import 'package:auto_route/annotations.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:things/custom_widgets/scaffold.dart';
import 'package:things/internet_connectivity_provider.dart';
import 'package:things/feature/user/logged_user_provider.dart';
import 'package:things/feature/home/hub_screen.dart';
import 'package:flutterfire_ui/auth.dart';
import 'package:things/router/app_router.dart';
import 'package:things/theme/theme.dart';
import 'package:things/theme/dynamic_theme.dart';
import 'package:url_launcher/url_launcher.dart';
import 'firebase_options.dart';
import 'l10n/wrapper.dart';
import 'utils/debug.dart';

// ignore: depend_on_referenced_packages
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  try {
    await FirebaseFirestore.instance.enablePersistence(); //https://firebase.flutter.dev/docs/firestore/usage/#access-data-offline
  } catch (e) {
    Debug.logWarning("Expected Error: ${e.toString()}");
  }
  FirebaseFirestore.instance.settings = const Settings(
    cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
    persistenceEnabled: true,
  ); // The default value is 40 MB. The threshold must be set to at least 1 MB, and can be set to Settings.CACHE_SIZE_UNLIMITED to disable garbage collection.
  FlutterFireUIAuth.configureProviders([
    const EmailProviderConfiguration(),
    const GoogleProviderConfiguration(clientId: "1090794595480-1mqnj0i0pebt8o4ecm73rknt47v5g2kd.apps.googleusercontent.com"),
  ]);

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  ThemeData themeData = ThemeCustom.defaultTheme;
  String systemLocale = "en";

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
      if (systemLocale == "ca" || systemLocale == "gl" || systemLocale == "eu") {
        Debug.log("Detected system language = '$systemLocale'. Switching to 'es'.");
        systemLocale = "es";
      }
    } catch (e) {
      systemLocale = "en";
    }
    Debug.log("System language = '$systemLocale'");
  }

  // make sure you don't initiate your router inside of the build function.
  final _appRouter = AppRouter();

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Provider(create: (context) => SomeOtherClass()),
        ChangeNotifierProvider(create: (context) => LoggedUserProvider()),
        ChangeNotifierProvider(create: (context) => InternetConnectivityProvider()),
      ],
      child: MaterialApp.router(
        theme: themeData,
        themeMode: themeData.brightness == Brightness.light ? ThemeMode.light : ThemeMode.dark,
        routerConfig: _appRouter.config(),
        locale: Locale.fromSubtags(languageCode: systemLocale),
        onGenerateTitle: (context) => localizedText(context).appName,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [
          Locale('en'), // English
          Locale('es'), // Spanish
        ],
      ),
    );
  }
}

@RoutePage()
class AuthGate extends StatefulWidget {
  const AuthGate({Key? key}) : super(key: key);

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late TapGestureRecognizer _tapTaCRecognizer;

  @override
  void initState() {
    super.initState();
    _tapTaCRecognizer = TapGestureRecognizer()
      ..onTap = () {
        launchUrl(Uri.parse("https://triunitystudios.com/WhatIsNextTerms.html"));
      };
  }

  @override
  void dispose() {
    _tapTaCRecognizer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return ScaffoldCustom(
            pageTitle: localizedText(context).loading(""),
            body: const Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        // User is not signed in
        if (!snapshot.hasData) {
          // SignInScreen configuration - help page: https://github.com/firebase/flutterfire/blob/master/packages/flutterfire_ui/doc/auth/integrating-your-first-screen.md#next-steps
          return SignInScreen(
            // no providerConfigs property - global configuration will be used instead

            subtitleBuilder: (context, action) {
              return Padding(
                padding: const EdgeInsets.only(bottom: ThemeCustom.spaceVertical),
                child: Text(
                  action == AuthAction.signIn ? '${localizedText(context).welcome} ${localizedText(context).signInRequest}' : '${localizedText(context).welcome} ${localizedText(context).registerRequest}',
                ),
              );
            },
            footerBuilder: (context, _) {
              return Padding(
                padding: const EdgeInsets.only(top: ThemeCustom.spaceVertical * 2),
                child: RichText(
                  text: TextSpan(text: '${localizedText(context).termsAndConditions} ', style: ThemeCustom.textTheme(context).bodyMedium, children: [
                    TextSpan(
                      text: localizedText(context).termsAndConditions,
                      style: TextStyle(color: ThemeCustom.colorScheme(context).tertiary),
                      recognizer: _tapTaCRecognizer,
                    )
                  ]),
                ),
              );
            },

            //Displayed only on vertical screens
            headerBuilder: (context, constraints, _) {
              return const Padding(
                padding: EdgeInsets.all(ThemeCustom.spaceSquared * 1.65),
                child: AspectRatio(
                  aspectRatio: 1,
                  // child: ClipRRect(
                  // borderRadius: BorderRadius.circular(100),
                  child: Image(image: AssetImage('assets/images/GuillemPoyPersonalLogo.png')),
                  // ),
                ),
              );
            },

            //Displayed only on horizontal screens
            sideBuilder: (context, constraints) {
              return Padding(
                padding: const EdgeInsets.all(ThemeCustom.spaceSquared * 1.65),
                child: AspectRatio(
                  aspectRatio: 1,
                  child: Padding(
                    padding: EdgeInsets.all((MediaQuery.of(context).size.width - MediaQuery.of(context).size.height) / 7),
                    // child: ClipRRect(
                    // borderRadius: BorderRadius.circular(100),
                    child: Image.asset('assets/images/GuillemPoyPersonalLogo.png'),
                    // ),
                  ),
                ),
              );
            },
          );
        }

        // Access the application if authenticated
        return HubScreen();
      },
    );
  }
}
