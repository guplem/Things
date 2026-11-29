import "package:auto_route/auto_route.dart";
import "package:firebase_auth/firebase_auth.dart";
import "package:firebase_ui_auth/firebase_ui_auth.dart";
import "package:flutter/foundation.dart";
import "package:flutter/gestures.dart";
import "package:flutter/material.dart";
import "package:things/global/app_config.dart";
import "package:things/module/auth/logged_user_service.dart";
import "package:things/module/user/data/user_fs.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/router/app_router.dart";
import "package:things/router/app_router.gr.dart";
import "package:things/theme/app_icons.dart";
import "package:things/theme/theme_custom.dart";
import "package:url_launcher/url_launcher.dart";

@RoutePage()
class LoginPage extends StatefulWidget {
  final void Function(bool didLogin)? onResult;

  const LoginPage({super.key, this.onResult});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  late TapGestureRecognizer _tapTaCRecognizer;
  late TapGestureRecognizer _tapDeployGuideRecognizer;
  bool didLoginFunctionCalled = false;

  @override
  void initState() {
    super.initState();
    _tapTaCRecognizer = TapGestureRecognizer()
      ..onTap = () {
        final String? url = AppConfig.termsAndConditionsUrl;
        if (url != null) launchUrl(Uri.parse(url));
      };
    _tapDeployGuideRecognizer = TapGestureRecognizer()..onTap = () => launchUrl(Uri.parse(AppConfig.deployYourOwnInstanceUrl));
  }

  @override
  void dispose() {
    _tapTaCRecognizer.dispose();
    _tapDeployGuideRecognizer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Note: This could probably be done with a ValueListenableBuilder from the LoggedUserService().userNotifier, but I opted to use the FirebaseAuth stream directly since it is directly attached to the Firebase Auth instance and avoids any potential issues with the ValueNotifier, Firestore, LoggedUserService, ...
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (BuildContext context, AsyncSnapshot<User?> snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return ScaffoldCustom(
            pageTitle: localizedText(context).loading(""),
            body: const Center(child: LoadingSpinnerIndicator()),
          );
        }

        // User is not signed in
        if (!snapshot.hasData) {
          // SignInScreen configuration - help page: https://github.com/firebase/flutterfire/blob/master/packages/flutterfire_ui/doc/auth/integrating-your-first-screen.md#next-steps
          // Firebase UI widget
          return SignInScreen(
            // no providerConfigs property - global configuration will be used instead
            subtitleBuilder: (BuildContext context, AuthAction action) {
              return Padding(
                padding: const EdgeInsets.only(bottom: ThemeCustom.spaceVertical),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      action == AuthAction.signIn
                          ? "${localizedText(context).welcome} ${localizedText(context).signInRequest}"
                          : "${localizedText(context).welcome} ${localizedText(context).registerRequest}",
                    ),
                    // In the subtitle, not the footer, so that a visitor reads it before the form, without a scroll on a phone.
                    Padding(
                      padding: const EdgeInsets.only(top: ThemeCustom.spaceVertical),
                      child: RichText(
                        text: TextSpan(
                          text: "${localizedText(context).personalInstanceNotice} ",
                          style: ThemeCustom.textTheme(context).bodySmall?.copyWith(color: ThemeCustom.colorScheme(context).onSurfaceVariant),
                          children: <InlineSpan>[
                            TextSpan(
                              text: localizedText(context).runYourOwnInstance,
                              style: TextStyle(color: ThemeCustom.colorScheme(context).tertiary, decoration: TextDecoration.underline),
                              recognizer: _tapDeployGuideRecognizer,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
            footerBuilder: (BuildContext context, _) {
              return Padding(
                padding: const EdgeInsets.only(top: ThemeCustom.spaceVertical * 2),
                child: Column(
                  children: <Widget>[
                    if (AppConfig.termsAndConditionsUrl != null)
                      RichText(
                        text: TextSpan(
                          text: "${localizedText(context).bySigningInYouAgreeToOur} ",
                          style: ThemeCustom.textTheme(context).bodyMedium,
                          children: [
                            TextSpan(
                              text: localizedText(context).termsAndConditions.toLowerCase(),
                              style: TextStyle(color: ThemeCustom.colorScheme(context).tertiary),
                              recognizer: _tapTaCRecognizer,
                            ),
                          ],
                        ),
                      ),
                    if (kDebugMode)
                      Padding(
                        padding: ThemeCustom.paddingVertical * 2,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: <Widget>[
                            FilledButton.icon(
                              onPressed: () => AppRouter().navigate(const SandboxRoute()),
                              icon: const Icon(AppIcons.debug),
                              label: const Text("Sandbox"),
                            ),
                            OutlinedButton.icon(
                              onPressed: () => AppRouter().navigate(const Material3DemoRoute()),
                              icon: const Icon(AppIcons.palette),
                              label: const Text("M3 demo"),
                            ),
                          ],
                        ),
                      ),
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
                    padding: EdgeInsets.all(
                      ((MediaQuery.of(context).size.width - MediaQuery.of(context).size.height) / 7).clamp(0.0, double.infinity),
                    ),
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

        // User is signed in
        // Display loading spinner until user is fetched from Firestore, then do the onResult function (which will probably navigate to another screen. If onResult is not provided, it will navigate to the HubRoute)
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
          },
        );
      },
    );
  }
}
