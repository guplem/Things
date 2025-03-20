import "package:auto_route/auto_route.dart";
import "package:flutter/foundation.dart";
import "package:flutter/material.dart";
import "package:firebase_ui_auth/firebase_ui_auth.dart";
import "package:things/feature/user/data/user_repository.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/feature/auth/logged_user_service.dart";
import "package:things/router/app_router.dart";
import "package:things/router/app_router.gr.dart";
import "package:things/theme/theme_custom.dart";
import "package:things/theme/dynamic_theme.dart";
import "package:package_info_plus/package_info_plus.dart";
import "package:url_launcher/url_launcher.dart";
import "package:things/flutter_essentials/library.dart";
import "package:flutter/services.dart";

@RoutePage()
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late int materialVersion;
  late ThemeMode themeMode;
  late Color colorSelected;
  late int daysUntilAutomaticDeletionOfFinalizedThings;
  late int daysUntilPermanentDeletionOfDeletedThings;
  late bool use24hourFormat;
  late final String userId;

  String? daysUntilAutomaticDeletionOfFinalizedThingsError;
  String? daysUntilPermanentDeletionOfDeletedThingsError;

  @override
  void initState() {
    super.initState();
    materialVersion = LoggedUserService().userNotifier.value!.materialVersion;
    colorSelected = Color(LoggedUserService().userNotifier.value!.colorSelected);
    bool? useLightMode = LoggedUserService().userNotifier.value!.useLightMode;
    themeMode = useLightMode == null ? ThemeMode.system : (useLightMode ? ThemeMode.light : ThemeMode.dark);
    daysUntilAutomaticDeletionOfFinalizedThings = LoggedUserService().userNotifier.value!.daysUntilAutomaticDeletionOfFinalizedThings;
    daysUntilPermanentDeletionOfDeletedThings = LoggedUserService().userNotifier.value!.daysUntilPermanentDeletionOfDeletedThings;
    use24hourFormat = LoggedUserService().userNotifier.value!.use24hourFormat;
    userId = LoggedUserService().userNotifier.value!.id ?? "No ID available";
  }

  @override
  Widget build(BuildContext context) {
    return ProfileScreen(
      appBar: AppBar(
        title: Text(localizedText(context).settings),
        leading: BackButton(onPressed: () {
          AppRouter().maybePop();
        }),
      ),
      // no providerConfigs property - global configuration will be used instead
      actions: [
        AuthStateChangeAction((BuildContext context, Object? user) {}),
        SignedOutAction((BuildContext context) {
          AppRouter().replaceAll([const LogoutRoute()]);
        }),
      ],

      children: [
        Padding(
          padding: const EdgeInsets.only(top: ThemeCustom.spaceVertical * 3.75, bottom: ThemeCustom.spaceVertical * 2.5),
          child: Text(
            localizedText(context).aesthetics,
            style: TextStyle(fontSize: ThemeCustom.textTheme(context).bodyLarge!.fontSize),
          ),
        ),
        Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
          // spaceBetween would follow better the aesthetics of the page but I didn't like it as much
          Tooltip(
            message: localizedText(context).toggleSomething(localizedText(context).brightness),
            child: TextButton.icon(
              icon: themeMode == ThemeMode.light ? const Icon(Icons.light_mode_rounded) : (themeMode == ThemeMode.dark ? const Icon(Icons.dark_mode_rounded) : const Icon(Icons.brightness_auto_rounded)),
              // There is no rounded variation of outlined icon
              onPressed: handleThemeModeChange,
              label: Text(localizedText(context).brightness),
            ),
          ),
          Tooltip(
            message: localizedText(context).switchToSomething("${localizedText(context).material} ${materialVersion == 3 ? 2 : 3}"),
            child: TextButton.icon(
              icon: materialVersion == 3 ? const Icon(Icons.filter_3_rounded) : const Icon(Icons.filter_2_rounded),
              onPressed: handleMaterialVersionChange,
              label: Text(localizedText(context).material),
            ),
          ),
          Tooltip(
            message: "${localizedText(context).change} ${localizedText(context).main} ${localizedText(context).color}",
            child: TextButton.icon(
                icon: const Icon(Icons.color_lens_rounded),
                label: Text(localizedText(context).color),
                onPressed: () {
                  showMenu(
                      context: context,
                      position: RelativeRect.fromLTRB(MediaQuery.of(context).size.width / 1.9, 0, double.infinity, 0),
                      //getColorPickerMenuPosition(context), //const RelativeRect.fromLTRB(100, 100, 100, 100),
                      initialValue: colorSelected,
                      color: ThemeCustom.colorScheme(context).surfaceContainerHighest,
                      items: List<PopupMenuItem<Color>>.generate(DynamicTheme.colorOptions.length, (int index) {
                        return PopupMenuItem<Color>(
                            value: DynamicTheme.colorOptions[index],
                            onTap: () => handleColorSelect(DynamicTheme.colorOptions[index]),
                            child: Wrap(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(left: ThemeCustom.spaceHorizontal * 0.625),
                                  child: Icon(
                                    DynamicTheme.colorOptions[index] != colorSelected ? Icons.color_lens_rounded : Icons.color_lens_outlined, // There is no rounded variation of outlined icon
                                    color: DynamicTheme.colorOptions[index],
                                  ),
                                ),
                                Padding(padding: const EdgeInsets.only(left: ThemeCustom.spaceHorizontal * 1.25), child: Text(DynamicTheme.colorText[index], style: ThemeCustom.textTheme(context).bodyLarge!.copyWith(color: ThemeCustom.colorScheme(context).onSurfaceVariant))),
                              ],
                            ));
                      }));
                }),
          ),
        ]),
        Padding(
          padding: const EdgeInsets.only(top: ThemeCustom.spaceVertical * 3.75, bottom: ThemeCustom.spaceVertical * 2.5),
          child: Text(
            localizedText(context).preferences,
            style: TextStyle(fontSize: ThemeCustom.textTheme(context).bodyLarge!.fontSize),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: ThemeCustom.spaceVertical),
          child: SwitchListTile(
            value: use24hourFormat,
            thumbIcon: switchThumbIcon,
            onChanged: (bool newValue) {
              handleHourFormatChange(newValue);
            },
            title: Text(localizedText(context).use24hourFormat),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: ThemeCustom.spaceVertical * 3.75, bottom: ThemeCustom.spaceVertical * 2.5),
          child: Text(
            "User Information",
            style: TextStyle(fontSize: ThemeCustom.textTheme(context).bodyLarge!.fontSize),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: ThemeCustom.spaceVertical),
          child: Row(
            children: [
              Expanded(
                child: TextFormField(
                  initialValue: userId,
                  readOnly: true,
                  decoration: InputDecoration(
                    labelText: "User ID",
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(ThemeCustom.borderRadiusStandardValue)),
                    contentPadding: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 12.0),
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.copy_rounded),
                tooltip: localizedText(context).copy,
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: userId));
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(localizedText(context).copied),
                      behavior: SnackBarBehavior.floating,
                      duration: const Duration(seconds: 2),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: ThemeCustom.spaceVertical * 3.75, bottom: ThemeCustom.spaceVertical * 2.5),
          child: Text(
            localizedText(context).tools,
            style: TextStyle(fontSize: ThemeCustom.textTheme(context).bodyLarge!.fontSize),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: ThemeCustom.spaceVertical),
          child: TextFormField(
            initialValue: daysUntilAutomaticDeletionOfFinalizedThings.toString(),
            keyboardType: TextInputType.number,
            // controller: controllerAutomaticDeletionFinalizedThings,
            decoration: InputDecoration(
              labelText: localizedText(context).timeUntilAutomaticDeletionOfFinalizedThings,
              suffixText: localizedText(context).day(2),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(ThemeCustom.borderRadiusStandardValue)),
              errorText: daysUntilAutomaticDeletionOfFinalizedThingsError,
            ),
            onChanged: (String newValue) {
              int? newValueInt = int.tryParse(newValue);
              setState(() {
                if (newValueInt == null) {
                  daysUntilAutomaticDeletionOfFinalizedThingsError = localizedText(context).invalid;
                } else {
                  daysUntilAutomaticDeletionOfFinalizedThingsError = null;
                  daysUntilAutomaticDeletionOfFinalizedThings = newValueInt;
                  saveUserSettingsInFS();
                }
              });
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: ThemeCustom.spaceVertical),
          child: TextFormField(
            initialValue: daysUntilPermanentDeletionOfDeletedThings.toString(),
            keyboardType: TextInputType.number,
            // controller: controllerAutomaticDeletionFinalizedThings,
            decoration: InputDecoration(
              labelText: localizedText(context).timeUntilPermanentDeletionOfDeletedThings,
              suffixText: localizedText(context).day(2),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(ThemeCustom.borderRadiusStandardValue)),
              errorText: daysUntilPermanentDeletionOfDeletedThingsError,
            ),
            onChanged: (String newValue) {
              int? newValueInt = int.tryParse(newValue);
              setState(() {
                if (newValueInt == null) {
                  daysUntilPermanentDeletionOfDeletedThingsError = localizedText(context).invalid;
                } else {
                  daysUntilPermanentDeletionOfDeletedThingsError = null;
                  daysUntilPermanentDeletionOfDeletedThings = newValueInt;
                  saveUserSettingsInFS();
                }
              });
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: ThemeCustom.spaceVertical),
          child: OutlinedButton.icon(
            icon: const Icon(Icons.delete_rounded),
            label: Text(localizedText(context).trash),
            onPressed: () => AppRouter().navigate(TrashRoute()),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: ThemeCustom.spaceVertical * 3.75, bottom: ThemeCustom.spaceVertical * 2.5),
          child: Text(
            localizedText(context).version,
            style: TextStyle(fontSize: ThemeCustom.textTheme(context).bodyLarge!.fontSize),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(left: ThemeCustom.spaceHorizontal * 0.4),
          child: FutureBuilder(
              future: PackageInfo.fromPlatform(),
              builder: (BuildContext context, AsyncSnapshot<PackageInfo> snapshot) {
                PackageInfo? packageInfo = snapshot.data;
                String appName = packageInfo?.appName ?? "AppName";
                String packageName = packageInfo?.packageName ?? "PackageName";
                String version = packageInfo?.version ?? "VersionNumber";
                String buildNumber = packageInfo?.buildNumber ?? "BuildNumber";
                return kDebugMode ? Text("DevMode\n$appName ($packageName)\nUpdate built on top of v $version build $buildNumber", textAlign: TextAlign.center) : Text("v$version ($buildNumber)");
              }),
        ), // VERSION
        if (kDebugMode)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: ThemeCustom.spaceVertical),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: ThemeCustom.spaceHorizontal,
              children: [
                FilledButton.tonalIcon(onPressed: () => AppRouter().navigate(const SandboxRoute()), icon: const Icon(Icons.construction_rounded), label: const Text("Sandbox")),
                OutlinedButton.icon(onPressed: () => AppRouter().navigate(const Material3DemoRoute()), icon: const Icon(Icons.construction_rounded), label: const Text("M3 Demo"))
              ],
            ),
          ),
        Padding(
          padding: const EdgeInsets.only(top: ThemeCustom.spaceVertical * 3.75, bottom: ThemeCustom.spaceVertical * 2.5),
          child: Text(
            localizedText(context).about,
            style: TextStyle(fontSize: ThemeCustom.textTheme(context).bodyLarge!.fontSize),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(left: ThemeCustom.spaceHorizontal * 0.4),
          child: GestureDetector(child: Text(localizedText(context).credits, textAlign: TextAlign.center), onTap: () => launchUrl(Uri.parse("https://triunitystudios.com"))),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  void handleThemeModeChange() {
    setState(() {
      switch (themeMode) {
        case ThemeMode.system:
          themeMode = ThemeMode.light;
          break;
        case ThemeMode.light:
          themeMode = ThemeMode.dark;
          break;
        case ThemeMode.dark:
          themeMode = ThemeMode.system;
          break;
      }
      DynamicTheme.instance.updateTheme(color: colorSelected, themeMode: themeMode, materialVersion: materialVersion);
      saveUserSettingsInFS();
    });
  }

  void handleMaterialVersionChange() {
    setState(() {
      materialVersion = materialVersion == 3 ? 2 : 3;
      DynamicTheme.instance.updateTheme(color: colorSelected, themeMode: themeMode, materialVersion: materialVersion);
      saveUserSettingsInFS();
    });
  }

  void handleColorSelect(Color color) {
    if (color != colorSelected) {
      setState(() {
        colorSelected = color;
        DynamicTheme.instance.updateTheme(color: colorSelected, themeMode: themeMode, materialVersion: materialVersion);
        saveUserSettingsInFS();
      });
    }
  }

  void handleHourFormatChange(bool newValue) {
    setState(() {
      use24hourFormat = newValue;
      saveUserSettingsInFS();
    });
  }

  void saveUserSettingsInFS() {
    UserRepository().set(objects: {
      LoggedUserService().userNotifier.value!.copyWith(
            colorSelected: colorSelected.toARGB32(),
            useLightMode: themeMode == ThemeMode.light ? true : (themeMode == ThemeMode.dark ? false : null),
            materialVersion: materialVersion,
            daysUntilAutomaticDeletionOfFinalizedThings: daysUntilAutomaticDeletionOfFinalizedThings,
            daysUntilPermanentDeletionOfDeletedThings: daysUntilPermanentDeletionOfDeletedThings,
            use24hourFormat: use24hourFormat,
          )
    });
  }

  RelativeRect getColorPickerMenuPosition(BuildContext context) {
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
