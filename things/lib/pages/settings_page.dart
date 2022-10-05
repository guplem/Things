import 'package:flutter/material.dart';
import 'package:flutterfire_ui/auth.dart';
import 'package:things/models/user_fs.dart';
import 'package:things/theme/dynamic_theme.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({required this.user, Key? key}) : super(key: key);

  final UserFS user;

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late int materialVersion;
  late bool useLightMode;
  late Color colorSelected;

  @override
  void initState() {
    materialVersion = widget.user.materialVersion;
    useLightMode = widget.user.useLightMode;
    colorSelected = Color(widget.user.colorSelected);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return ProfileScreen(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      // no providerConfigs property - global configuration will be used instead
      actions: [
        SignedOutAction((context) {
          Navigator.pushReplacementNamed(context, '/');
        }),
      ],

      children: [
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 10),
          child: Text("Aesthetics"),
        ),
        Row(
          children: [
            IconButton(
              icon: useLightMode ? const Icon(Icons.wb_sunny_outlined) : const Icon(Icons.wb_sunny),
              onPressed: handleBrightnessChange,
              tooltip: "Toggle brightness",
            ),
            IconButton(
              icon: materialVersion == 3 ? const Icon(Icons.filter_3) : const Icon(Icons.filter_2),
              onPressed: handleMaterialVersionChange,
              tooltip: "Switch to Material ${materialVersion == 3 ? 2 : 3}",
            ),
            PopupMenuButton(
              icon: Icon(Icons.color_lens, color: colorSelected),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              itemBuilder: (context) {
                return List.generate(DynamicTheme.colorOptions.length, (index) {
                  return PopupMenuItem(
                      value: index,
                      child: Wrap(
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(left: 10),
                            child: Icon(
                              DynamicTheme.colorOptions[index] == colorSelected ? Icons.color_lens : Icons.color_lens_outlined,
                              color: DynamicTheme.colorOptions[index],
                            ),
                          ),
                          Padding(padding: const EdgeInsets.only(left: 20), child: Text(DynamicTheme.colorText[index]))
                        ],
                      ));
                });
              },
              onSelected: handleColorSelect,
            ),
          ],
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  void handleBrightnessChange() {
    setState(() {
      useLightMode = !useLightMode;
      saveUserSettings();
      DynamicTheme.instance.updateTheme(color: colorSelected, useLightMode: useLightMode, materialVersion: materialVersion);
    });
  }

  void handleMaterialVersionChange() {
    setState(() {
      materialVersion = materialVersion == 3 ? 2 : 3;
      saveUserSettings();
      DynamicTheme.instance.updateTheme(color: colorSelected, useLightMode: useLightMode, materialVersion: materialVersion);
    });
  }

  void handleColorSelect(int value) {
    setState(() {
      colorSelected = DynamicTheme.colorOptions[value];
      saveUserSettings();
      DynamicTheme.instance.updateTheme(color: colorSelected, useLightMode: useLightMode, materialVersion: materialVersion);
    });
  }

  void saveUserSettings() {
    UserFS.saveLoggedUser(widget.user.copyWith(
      colorSelected: colorSelected.value,
      useLightMode: useLightMode,
      materialVersion: materialVersion,
    ));
  }
}
