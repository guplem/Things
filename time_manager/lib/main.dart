// flutter and ui libraries
import 'package:flutter/material.dart';

// amplify packages we will need to use
import 'package:amplify_flutter/amplify_flutter.dart';
import 'package:amplify_datastore/amplify_datastore.dart';
import 'package:amplify_api/amplify_api.dart';
import 'package:amplify_auth_cognito/amplify_auth_cognito.dart';
import 'package:amplify_authenticator/amplify_authenticator.dart';
import 'package:restart_app/restart_app.dart';
import 'package:time_manager/pages/task_explorer_page.dart';
import 'package:time_manager/theme/custom_theme.dart';
import 'package:time_manager/utils.dart';
import 'package:time_manager/widgets/elevated_button_custom.dart';

// amplify configuration and models that should have been generated for you
import 'amplifyconfiguration.dart';
import 'models/ModelProvider.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatefulWidget {
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  // amplify plugins
  final AmplifyDataStore _dataStorePlugin = AmplifyDataStore(modelProvider: ModelProvider.instance);
  final AmplifyAPI _apiPlugin = AmplifyAPI();
  final AmplifyAuthCognito _authPlugin = AmplifyAuthCognito();

  @override
  void initState() {
    // kick off app initialization
    _initializeApp();

    super.initState();
  }

  @override
  void dispose() {
    // to be filled in a later step
    super.dispose();
  }

  Future<void> _initializeApp() async {
    // configure Amplify
    await _configureAmplify();
  }

  Future<void> _configureAmplify() async {
    try {
      // add Amplify plugins
      await Amplify.addPlugins([_dataStorePlugin, _apiPlugin, _authPlugin]);

      // configure Amplify
      // note that Amplify cannot be configured more than once!
      // During hot reload, depending on how and when you are calling Amplify.configure, you may wish to check whether or not Amplify has already been configured using Amplify.isConfigured because it should not be configured more than once.
      await Amplify.configure(amplifyconfig);
    } catch (e) {
      // error handling can be improved for sure!
      // but this will be sufficient for the purposes of this tutorial
      print('An error occurred while configuring Amplify: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Authenticator(
      child: MaterialApp(
        theme: CustomTheme.theme,
        // ThemeData(
        //   useMaterial3: true,
        //   textTheme: GoogleFonts.latoTextTheme(textTheme).copyWith(
        //     body1: GoogleFonts.oswald(textStyle: textTheme.body1),
        //   ),
        // ),
        builder: Authenticator.builder(),
        home: //TaskExplorerPage(),
            FutureBuilder<void>(
                future: _saveCurrentUser(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    // TODO: Probably it is not necessary to show a CircularProgressIndicator. A SizedBox.shrink might be enough
                    return const Center(child: CircularProgressIndicator(color: Colors.green));
                  } else {
                    if (snapshot.hasError) {
                      return Scaffold(
                        body: Padding(
                          padding: CustomTheme.standardHorizontalPadding,
                          child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text("Something went wrong.", style: Theme.of(context).textTheme.headline5),
                            const SizedBox(height: CustomTheme.standardSeparation / 2),
                            Text("${snapshot.error}"),
                            const SizedBox(height: CustomTheme.standardSeparation * 2),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                ElevatedButtonCustom(child: const Text("Restart app"), onPressed: () => Restart.restartApp()),
                              ],
                            )
                          ]),
                        ),
                      );
                    }
                    return TaskExplorerPage();
                  }
                }),
      ),
    );
  }

  Future<void> _saveCurrentUser() async {
    do {
      while (!Amplify.isConfigured) {
        await Future.delayed(const Duration(milliseconds: 5), () {});
      }

      AuthUser user;
      Utils.userId = "";

      // The intention of this was to remove the error that appears after doing the first login of the app... didn't work...
      // bool repeatUserFetch = false;
      // do {
      //   try {
      user = await Amplify.Auth.getCurrentUser();
      Utils.userId = user.userId;
      //   } catch (e) {
      //     repeatUserFetch = true;
      //     await Future.delayed(const Duration(milliseconds: 5), () {});
      //   }
      // } while (repeatUserFetch);

      if (Utils.userId == "") await Future.delayed(const Duration(milliseconds: 5), () {});
    } while (Utils.userId == "");
  }
}

/*  // OLD TRY AT PAGE ROUTING WITH NAMED ROUTES // */ /*

import 'package:flutter/material.dart';
import 'package:time_manager/auth_page.dart';
import 'package:time_manager/task_explorer_page.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Task Manager',
      initialRoute: '/', // Start the app with the "/" named route // Warning: When using initialRoute, don’t define a home property.
      routes: {
        '/': (context) => const TaskExplorer(),
        '/auth': (context) => const AuthPage(), // TODO: https://docs.flutter.dev/cookbook/navigation/navigate-with-arguments
      },
    );
  }
}
*/
