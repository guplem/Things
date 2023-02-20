import 'package:flutter/material.dart';
import 'package:flutterfire_ui/auth.dart';
import 'package:provider/provider.dart';
import 'package:things/poy/theme/component_screen.dart';
import 'package:things/poy/utils/flutter_shortcuts.dart';
import 'package:things/feature/user/logged_user_provider.dart';
import 'package:things/feature/user/model/user_fs.dart';
import 'package:things/poy/theme/custom_theme.dart';
import 'package:things/poy/theme/dynamic_theme.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({Key? key}) : super(key: key);

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late int materialVersion;
  late bool useLightMode;
  late Color colorSelected;

  @override
  void initState() {
    materialVersion = Provider.of<LoggedUserProvider>(context, listen: false).user.materialVersion;
    useLightMode = Provider.of<LoggedUserProvider>(context, listen: false).user.useLightMode;
    colorSelected = Color(Provider.of<LoggedUserProvider>(context, listen: false).user.colorSelected);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return ProfileScreen(
      appBar: AppBar(
        title: const Text('Settings'),
        leading: BackButton(onPressed: () {
          UserFS.saveUpdatedLoggedUserAuthDataToFS(context);
          Navigator.of(context).pop();
        }),
      ),
      // no providerConfigs property - global configuration will be used instead
      actions: [
        AuthStateChangeAction((context, user) {
          if (user != null) {
            UserFS.saveUpdatedLoggedUserAuthDataToFS(context);
          }
        }),
        SignedOutAction((context) {
          Navigator.pushReplacementNamed(context, '/');
        }),
      ],

      children: [
        Padding(
          padding: const EdgeInsets.only(top: CustomTheme.spaceVertical * 3.75, bottom: CustomTheme.spaceVertical * 2.5),
          child: Text(
            "Aesthetics",
            style: TextStyle(fontSize: Theme.of(context).textTheme.bodyLarge!.fontSize),
          ),
        ),
        Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
          // spaceBetween would follow better the aesthetics of the page but I didn't like it as much
          Tooltip(
            message: "Toggle brightness",
            child: TextButton.icon(
              icon: useLightMode ? const Icon(Icons.wb_sunny_outlined) : const Icon(Icons.wb_sunny_rounded), // There is no rounded variation of outlined icon
              onPressed: handleBrightnessChange,
              label: const Text("Brightness"),
            ),
          ),
          Tooltip(
            message: "Switch to Material ${materialVersion == 3 ? 2 : 3}",
            child: TextButton.icon(
              icon: materialVersion == 3 ? const Icon(Icons.filter_3_rounded) : const Icon(Icons.filter_2_rounded),
              onPressed: handleMaterialVersionChange,
              label: const Text("Material"),
            ),
          ),
          Tooltip(
            message: "Change main color",
            child: TextButton.icon(
                icon: const Icon(Icons.color_lens_rounded),
                label: const Text("Color"),
                onPressed: () {
                  showMenu(
                      context: context,
                      position: RelativeRect.fromLTRB(MediaQuery.of(context).size.width / 1.9, 0, double.infinity, 0),
                      //getColorPickerMenuPosition(context), //const RelativeRect.fromLTRB(100, 100, 100, 100),
                      initialValue: colorSelected,
                      color: Theme.of(context).colorScheme.surfaceVariant,
                      items: List.generate(DynamicTheme.colorOptions.length, (index) {
                        return PopupMenuItem(
                            value: DynamicTheme.colorOptions[index],
                            onTap: () => handleColorSelect(DynamicTheme.colorOptions[index]),
                            child: Wrap(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(left: CustomTheme.spaceHorizontal * 0.625),
                                  child: Icon(
                                    DynamicTheme.colorOptions[index] != colorSelected ? Icons.color_lens_rounded : Icons.color_lens_outlined, // There is no rounded variation of outlined icon
                                    color: DynamicTheme.colorOptions[index],
                                  ),
                                ),
                                Padding(
                                    padding: const EdgeInsets.only(left: CustomTheme.spaceHorizontal * 1.25),
                                    child: Text(DynamicTheme.colorText[index], style: Theme.of(context).textTheme.bodyText1!.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant))),
                              ],
                            ));
                      }));
                }),
          ),
        ]),
        Padding(
          padding: const EdgeInsets.only(top: CustomTheme.spaceVertical),
          child: ElevatedButton(
            child: Text("Visual demo"),
            onPressed: () => FlutterShortcuts.pushPage(context, const ComponentScreen(showNavBottomBar: true)),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: CustomTheme.spaceVertical * 3.75, bottom: CustomTheme.spaceVertical * 2.5),
          child: Text(
            "Version",
            style: TextStyle(fontSize: Theme.of(context).textTheme.bodyLarge!.fontSize),
          ),
        ),
        const Padding(
          padding: EdgeInsets.only(left: CustomTheme.spaceHorizontal * 0.4),
          child: Text("0.4.2"), // TODO: https://stackoverflow.com/a/73882989/7927429
        ), // VERSION
        const SizedBox(height: 20),
      ],
    );
  }

  void handleBrightnessChange() {
    setState(() {
      useLightMode = !useLightMode;
      DynamicTheme.instance.updateTheme(color: colorSelected, useLightMode: useLightMode, materialVersion: materialVersion);
      saveUserSettingsInFS();
    });
  }

  void handleMaterialVersionChange() {
    setState(() {
      materialVersion = materialVersion == 3 ? 2 : 3;
      DynamicTheme.instance.updateTheme(color: colorSelected, useLightMode: useLightMode, materialVersion: materialVersion);
      saveUserSettingsInFS();
    });
  }

  void handleColorSelect(Color color) {
    if (color != colorSelected) {
      setState(() {
        colorSelected = color;
        DynamicTheme.instance.updateTheme(color: colorSelected, useLightMode: useLightMode, materialVersion: materialVersion);
        saveUserSettingsInFS();
      });
    }
  }

  void saveUserSettingsInFS() {
    UserFS.saveLoggedUser(
        Provider.of<LoggedUserProvider>(context, listen: false).user.copyWith(
              colorSelected: colorSelected.value,
              useLightMode: useLightMode,
              materialVersion: materialVersion,
            ),
        context: context);
  }

  getColorPickerMenuPosition(context) {
    final RenderBox button = context.findRenderObject()! as RenderBox;
    Offset offset = Offset.zero;
    final RenderBox overlay = Navigator.of(context).overlay!.context.findRenderObject()! as RenderBox;
    return RelativeRect.fromRect(
      Rect.fromPoints(
        button.localToGlobal(offset, ancestor: overlay),
        button.localToGlobal(button.size.bottomRight(Offset.zero) + offset, ancestor: overlay),
      ),
      Offset.zero & overlay.size,
    );
  }
}
