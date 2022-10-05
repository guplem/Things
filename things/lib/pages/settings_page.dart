import 'package:flutter/material.dart';
import 'package:flutterfire_ui/auth.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ProfileScreen(
      appBar: AppBar(
        title: Text('Settings'),
      ),
      // no providerConfigs property - global configuration will be used instead
      actions: [
        SignedOutAction((context) {
          Navigator.pushReplacementNamed(context, '/');
        }),
      ],
      children: [
        // Text("Settings here!"), // TODO: Custom settings
      ],
    );
  }
}
