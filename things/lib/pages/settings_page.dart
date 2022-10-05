import 'package:flutter/material.dart';
import 'package:flutterfire_ui/auth.dart';
import 'package:things/theme/custom_theme.dart';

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
        ElevatedButton(onPressed: () => DynamicTheme.instance.updateTheme(color: Colors.red, useLightMode: true), child: Text("Color 1l")),
        ElevatedButton(onPressed: () => DynamicTheme.instance.updateTheme(color: Colors.green, useLightMode: true), child: Text("Color 2l")),
        ElevatedButton(onPressed: () => DynamicTheme.instance.updateTheme(color: Colors.red, useLightMode: false), child: Text("Color 1d")),
        ElevatedButton(onPressed: () => DynamicTheme.instance.updateTheme(color: Colors.green, useLightMode: false), child: Text("Color 2d")),
      ],
    );
  }
}
