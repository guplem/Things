import 'package:amplify_auth_cognito/amplify_auth_cognito.dart';
import 'package:amplify_flutter/amplify_flutter.dart';
import 'package:flutter/material.dart';
import 'package:time_manager/models/ModelProvider.dart';
import 'package:time_manager/theme/custom_theme.dart';
import 'package:time_manager/widgets/big_title.dart';
import 'package:time_manager/widgets/section_title.dart';
import 'package:time_manager/widgets/tasks/configuration/task_duration_configuration.dart';
import 'package:time_manager/widgets/tasks/configuration/task_priority_configuration.dart';
import 'package:time_manager/widgets/text_form_field_custom.dart';
import 'package:time_manager/poy/utils/debug.dart';
import 'package:time_manager/poy/utils/flutter_shortcuts.dart';
import 'package:time_manager/utils.dart';

class SettingsPage extends StatefulWidget {
  SettingsPage({Key? key}) : super(key: key);

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final _usernameController = TextEditingController();
  UserData? userData;

  @override
  void initState() {
    _usernameController.addListener(() => setState(() {}));
    super.initState();

    Utils.getUserData().then((value) {
      userData = value;
      if (userData != null) {
        _usernameController.text = userData?.username ?? "";
        Debug.log("User data received = '${userData}'");
      }
      else {
        Debug.logError("User data is null in the settings page");
      }
      setState(() {});
    });
  }

  @override
  void dispose() {
    _usernameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const SectionTitle("Settings"),
      ),
      floatingActionButton: Visibility(
        child: FloatingActionButton.extended(
          onPressed: () => _saveSettings(),
          tooltip: 'Save the settings',
          label: Row(
            children: const [Icon(Icons.save), Text('  Save ')], // Spaces for proper positioning of icon-text inside the button
          ),
        ),
      ),
      body: userData == null
          ? const Padding(padding: CustomTheme.standardHorizontalPadding, child: Center(child: CircularProgressIndicator(color: Colors.blue)))
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormFieldCustom(controller: _usernameController, label: 'Username', note: "If you choose a username, people will be able to share tasks with you using this username."),
                const SizedBox(height: CustomTheme.standardSeparation * 4),
                Flexible(
                  child: FutureBuilder<List<AuthUserAttribute>>(
                    future: Amplify.Auth.fetchUserAttributes(), // a previously-obtained Future<String> or null
                    builder: (context, snapshot) {
                      if (snapshot.hasData) {
                        return ListView.builder(
                            shrinkWrap: true,
                            itemCount: snapshot.data!.length,
                            itemBuilder: (context, index) {
                              return Padding(
                                padding: CustomTheme.standardHorizontalPadding.copyWith(bottom: CustomTheme.standardSeparation),
                                child: Text("${snapshot.data![index].userAttributeKey}: ${snapshot.data![index].value}"),
                              );
                            });
                      }
                      return const Padding(padding: CustomTheme.standardHorizontalPadding, child: Center(child: CircularProgressIndicator(color: Colors.pink)));
                    },
                  ),
                ),
                
                Flexible(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: CustomTheme.standardSeparation*2),
                      Padding(
                        padding: CustomTheme.standardHorizontalPadding.copyWith(bottom: CustomTheme.standardSeparation),
                        child: Text("AWS UserID stored in RAM:\n${Utils.userId}"),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Future<void> _saveSettings() async {
    if (userData == null) {
      return;
    }

    String username = _usernameController.text;

    try {
      UserData newUserData = userData!.copyWith(username: username.isNotEmpty ? username : ""); // TODO: Change to NULL when the issue of uploading null things is fixed
      //Debug.log("Username isNotEmpty? ${ username.isNotEmpty}. newUserData username = '${newUserData.username}'");
      await Amplify.DataStore.save(newUserData);
      Debug.log("UserData saved: '${newUserData}'");
      FlutterShortcuts.pop(context);
    } catch (e) {
      Debug.logError('An error occurred while saving UserData: $e');
    }
  }
}
