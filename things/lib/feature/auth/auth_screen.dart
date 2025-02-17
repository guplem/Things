import "package:auto_route/auto_route.dart";
import "package:firebase_auth/firebase_auth.dart";
import "package:firebase_ui_auth/firebase_ui_auth.dart";
import "package:flutter/foundation.dart";
import "package:flutter/gestures.dart";
import "package:flutter/material.dart";
import "package:things/feature/auth/logged_user_service.dart";
import "package:things/feature/user/data/user_fs.dart";
import "package:things/feature/user/data/user_repository.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/router/app_router.dart";
import "package:things/router/app_router.gr.dart";
import "package:things/theme/theme_custom.dart";
import "package:url_launcher/url_launcher.dart";

@RoutePage()
class AuthScreen extends StatefulWidget {
  final void Function(bool didLogin)? onResult;

  const AuthScreen({super.key, this.onResult});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  late TapGestureRecognizer _tapTaCRecognizer;
  bool didLoginFunctionCalled = false;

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
      builder: (BuildContext context, AsyncSnapshot<User?> snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return ScaffoldCustom(
            pageTitle: localizedText(context).loading(""),
            body: const Center(
              child: LoadingSpinnerIndicator(),
            ),
          );
        }

        // User is not signed in
        if (!snapshot.hasData) {
          // SignInScreen configuration - help page: https://github.com/firebase/flutterfire/blob/master/packages/flutterfire_ui/doc/auth/integrating-your-first-screen.md#next-steps
          return SignInScreen(
            // no providerConfigs property - global configuration will be used instead

            subtitleBuilder: (BuildContext context, AuthAction action) {
              return Padding(
                padding: const EdgeInsets.only(bottom: ThemeCustom.spaceVertical),
                child: Text(
                  action == AuthAction.signIn ? "${localizedText(context).welcome} ${localizedText(context).signInRequest}" : "${localizedText(context).welcome} ${localizedText(context).registerRequest}",
                ),
              );
            },
            footerBuilder: (BuildContext context, _) {
              return Padding(
                padding: const EdgeInsets.only(top: ThemeCustom.spaceVertical * 2),
                child: Column(
                  children: <Widget>[
                    RichText(
                      text: TextSpan(text: "${localizedText(context).bySigningInYouAgreeToOur} ", style: ThemeCustom.textTheme(context).bodyMedium, children: [
                        TextSpan(
                          text: localizedText(context).termsAndConditions.toLowerCase(),
                          style: TextStyle(color: ThemeCustom.colorScheme(context).tertiary),
                          recognizer: _tapTaCRecognizer,
                        )
                      ]),
                    ),
                    if (kDebugMode)
                      Padding(
                        padding: ThemeCustom.paddingVertical * 2,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: <Widget>[
                            FilledButton.icon(onPressed: () => AppRouter().navigate(const SandboxRoute()), icon: const Icon(Icons.construction_rounded), label: const Text("Sandbox")),
                            OutlinedButton.icon(onPressed: () => AppRouter().navigate(const Material3DemoRoute()), icon: const Icon(Icons.palette_rounded), label: const Text("M3 demo")),
                          ],
                        ),
                      )
                  ],
                ),
              );
            },

            //Displayed only on vertical screens
            headerBuilder: (BuildContext context, BoxConstraints constraints, _) {
              return const Padding(
                padding: EdgeInsets.all(ThemeCustom.spaceSquared * 1.65),
                child: AspectRatio(
                  aspectRatio: 1,
                  // child: ClipRRect(
                  // borderRadius: BorderRadius.circular(100),
                  child: Image(image: AssetImage("assets/images/iconHD.png")),
                  // ),
                ),
              );
            },

            //Displayed only on horizontal screens
            sideBuilder: (BuildContext context, BoxConstraints constraints) {
              return Padding(
                padding: const EdgeInsets.all(ThemeCustom.spaceSquared * 1.65),
                child: AspectRatio(
                  aspectRatio: 1,
                  child: Padding(
                    padding: EdgeInsets.all((MediaQuery.of(context).size.width - MediaQuery.of(context).size.height) / 7),
                    // child: ClipRRect(
                    // borderRadius: BorderRadius.circular(100),
                    child: Image.asset("assets/images/iconHD.png"),
                    // ),
                  ),
                ),
              );
            },
          );
        }

        // Returns a widget that will be in charge of creating the user in the database if it does not exist and setting the user in the LoggedUserService
        // TODO: This shouldn't be a widget, but a function in the LoggedUserService or UserRepository
        return StreamBuilder<UserFS?>(
          stream: UserRepository().fetchFirebaseAuthLoggedUser().stream(),
          builder: (BuildContext context, AsyncSnapshot<UserFS?> snapshot) {
            if (snapshot.connectionState != ConnectionState.waiting && snapshot.hasData) {
              UserFS loggedUser = snapshot.data!;
              // Post frame callback
              WidgetsBinding.instance.addPostFrameCallback((_) {
                LoggedUserService().setUser(loggedUser);
              });
            } else if (snapshot.connectionState != ConnectionState.waiting && !snapshot.hasData) {
              // User does not exist
              UserRepository().create();
            }

            // This message should not be visible (for long). Route should have be accessed immediately using the widget.onResult in the AuthGuard.
            return ValueListenableBuilder<UserFS?>(
                valueListenable: LoggedUserService().userNotifier,
                child: ScaffoldCustom(
                  body: LoadingSpinnerIndicatorFullscreen(text: localizedText(context).loginSuccessful),
                  pageTitle: localizedText(context).loginSuccessful,
                ),
                builder: (BuildContext context, UserFS? value, Widget? child) {
                  if (value != null) {
                    // User is logged in
                    if (widget.onResult != null) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (!didLoginFunctionCalled) {
                          widget.onResult!(true);
                          setState(() {
                            didLoginFunctionCalled = true;
                          });
                        }
                      });
                    } else {
                      // Just in case, but shouldn't be necessary
                      AppRouter().replace(const HubRoute());
                    }
                  }

                  return child!;
                });
          },
        );
      },
    );
  }
}
