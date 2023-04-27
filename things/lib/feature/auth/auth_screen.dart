import 'package:auto_route/auto_route.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutterfire_ui/auth.dart';
import 'package:things/custom_widgets/scaffold.dart';
import 'package:things/feature/user/logged_user_provider.dart';
import 'package:things/feature/user/model/user_fs.dart';
import 'package:things/l10n/wrapper.dart';
import 'package:things/router/app_router.gr.dart';
import 'package:things/theme/theme.dart';
import 'package:things/utils/debug.dart';
import 'package:things/utils/provider.dart';
import 'package:things/widgets/loading_spinner_indicator.dart';
import 'package:url_launcher/url_launcher.dart';

@RoutePage()
class AuthScreen extends StatefulWidget {
  final void Function(bool didLogin)? onResult;

  const AuthScreen({Key? key, this.onResult}) : super(key: key);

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
                  action == AuthAction.signIn
                      ? '${localizedText(context).welcome} ${localizedText(context).signInRequest}'
                      : '${localizedText(context).welcome} ${localizedText(context).registerRequest}',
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

        return StreamBuilder<DocumentSnapshot<UserFS>>(
          stream: UserFS.loggedUserStream(),
          builder: (context, AsyncSnapshot<DocumentSnapshot<UserFS>> snapshot) {
            if (snapshot.connectionState != ConnectionState.waiting && snapshot.hasData && snapshot.data!.exists) {
              UserFS? loggedUser = snapshot.data!.data();
              // Post frame callback
              WidgetsBinding.instance.addPostFrameCallback((_) {
                getProvider<LoggedUserProvider>(context, listen: false).setAndNotifyIfUpdated(loggedUser);
              });
            }
            if (getProvider<LoggedUserProvider>(context, listen: true).userIsLogged) {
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
                context.router.replace(HubRoute());
              }
            }
            // This message should not be visible (for long). Route should have be accessed immediately using the widget.onResult in the AuthGuard.
            return ScaffoldCustom(
              contentFillFullWidth: true,
              body: LoadingSpinnerIndicatorFullscreen(text: localizedText(context).loginSuccessful),
              pageTitle: localizedText(context).loginSuccessful,
            );
          },
        );
      },
    );
  }
}
