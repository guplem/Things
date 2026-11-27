import "package:auto_route/auto_route.dart";
import "package:firebase_ui_auth/firebase_ui_auth.dart";
import "package:flutter/foundation.dart";
import "package:flutter/material.dart";
import "package:flutter/services.dart";
import "package:package_info_plus/package_info_plus.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/global/app_config.dart";
import "package:things/global/build_info.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/module/auth/logged_user_service.dart";
import "package:things/module/user/data/user_repository.dart";
import "package:things/router/app_router.dart";
import "package:things/router/app_router.gr.dart";
import "package:things/theme/app_icons.dart";
import "package:things/theme/theme_custom.dart";
import "package:things/theme/theme_dynamic.dart";
import "package:url_launcher/url_launcher.dart";

@RoutePage()
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

// Define enums for the SegmentedButton selectors
enum MaterialVersionOption { material2, material3 }

class _SettingsPageState extends State<SettingsPage> {
  late int materialVersion;
  late ThemeMode themeMode;
  late Color colorSelected;
  late int daysUntilAutomaticDeletionOfFinalizedThings;
  late int daysUntilPermanentDeletionOfDeletedThings;
  late bool use24hourFormat;
  late bool startSessionWithShortTask;
  late final String userId;

  // Add these variables to use with SegmentedButton
  late MaterialVersionOption materialVersionOption;

  String? daysUntilAutomaticDeletionOfFinalizedThingsError;
  String? daysUntilPermanentDeletionOfDeletedThingsError;

  @override
  void initState() {
    super.initState();
    materialVersion = LoggedUserService().userNotifier.value!.materialVersion;
    materialVersionOption = materialVersion == 3 ? MaterialVersionOption.material3 : MaterialVersionOption.material2;
    colorSelected = Color(LoggedUserService().userNotifier.value!.colorSelected);
    bool? useLightMode = LoggedUserService().userNotifier.value!.useLightMode;
    themeMode = useLightMode == null ? ThemeMode.system : (useLightMode ? ThemeMode.light : ThemeMode.dark);
    daysUntilAutomaticDeletionOfFinalizedThings = LoggedUserService().userNotifier.value!.daysUntilAutomaticDeletionOfFinalizedThings;
    daysUntilPermanentDeletionOfDeletedThings = LoggedUserService().userNotifier.value!.daysUntilPermanentDeletionOfDeletedThings;
    use24hourFormat = LoggedUserService().userNotifier.value!.use24hourFormat;
    startSessionWithShortTask = LoggedUserService().userNotifier.value!.startSessionWithShortTask;
    userId = LoggedUserService().userNotifier.value!.id ?? "No ID available";
  }

  @override
  Widget build(BuildContext context) {
    // Firebase UI widget
    return ProfileScreen(
      appBar: AppBar(title: Text(localizedText(context).settings), leading: const AppBarBackButton()),
      // no providerConfigs property - global configuration will be used instead
      // ProfileScreen's delete button deletes the account with a single tap by default.
      // deleteConfirmation only runs when showDeleteConfirmationDialog is true, so both
      // are required to force our heavy warning before the account is deleted.
      showDeleteConfirmationDialog: true,
      deleteConfirmation: _confirmDeleteAccount,
      actions: [
        AuthStateChangeAction((BuildContext context, Object? user) {}),
        SignedOutAction((BuildContext context) {
          AppRouter().replaceAll([const LogoutRoute()]);
        }),
      ],

      children: [
        Padding(
          padding: const EdgeInsets.only(top: ThemeCustom.spaceVertical * 3.75, bottom: ThemeCustom.spaceVertical * 2.5),
          child: Text(localizedText(context).aesthetics, style: TextStyle(fontSize: ThemeCustom.textTheme(context).bodyLarge!.fontSize)),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: ThemeCustom.spaceHorizontal),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(localizedText(context).brightness, style: TextStyle(fontSize: ThemeCustom.textTheme(context).bodyMedium!.fontSize)),
              const SizedBox(height: ThemeCustom.spaceVertical),
              SegmentedButton<ThemeMode>(
                segments: <ButtonSegment<ThemeMode>>[
                  ButtonSegment<ThemeMode>(value: ThemeMode.light, label: Text(localizedText(context).light), icon: const Icon(AppIcons.themeLight)),
                  ButtonSegment<ThemeMode>(value: ThemeMode.system, label: Text(localizedText(context).system), icon: const Icon(AppIcons.themeAuto)),
                  ButtonSegment<ThemeMode>(value: ThemeMode.dark, label: Text(localizedText(context).dark), icon: const Icon(AppIcons.themeDark)),
                ],
                selected: <ThemeMode>{themeMode},
                onSelectionChanged: (Set<ThemeMode> newSelection) {
                  setState(() {
                    themeMode = newSelection.first;
                    handleThemeModeChange(themeMode);
                  });
                },
              ),
              const SizedBox(height: ThemeCustom.spaceVertical * 2),
              Text(localizedText(context).material, style: TextStyle(fontSize: ThemeCustom.textTheme(context).bodyMedium!.fontSize)),
              const SizedBox(height: ThemeCustom.spaceVertical),
              SegmentedButton<MaterialVersionOption>(
                segments: <ButtonSegment<MaterialVersionOption>>[
                  ButtonSegment<MaterialVersionOption>(
                    value: MaterialVersionOption.material2,
                    label: Text("${localizedText(context).material} 2"),
                    icon: const Icon(AppIcons.material2),
                  ),
                  ButtonSegment<MaterialVersionOption>(
                    value: MaterialVersionOption.material3,
                    label: Text("${localizedText(context).material} 3"),
                    icon: const Icon(AppIcons.material3),
                  ),
                ],
                selected: <MaterialVersionOption>{materialVersionOption},
                onSelectionChanged: (Set<MaterialVersionOption> newSelection) {
                  setState(() {
                    materialVersionOption = newSelection.first;
                    handleMaterialVersionChange(materialVersionOption);
                  });
                },
              ),
              const SizedBox(height: ThemeCustom.spaceVertical * 2),
              Text(localizedText(context).color, style: TextStyle(fontSize: ThemeCustom.textTheme(context).bodyMedium!.fontSize)),
              const SizedBox(height: ThemeCustom.spaceVertical),
              Tooltip(
                message: "${localizedText(context).change} ${localizedText(context).main} ${localizedText(context).color}",
                child: OutlinedButton.icon(
                  icon: const Icon(AppIcons.colorPicker),
                  label: Text(ThemeDynamic.colorText[ThemeDynamic.colorOptions.indexOf(colorSelected)]),
                  onPressed: () {
                    _showColorPickerDialog(context);
                  },
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: ThemeCustom.spaceVertical * 3.75, bottom: ThemeCustom.spaceVertical * 2.5),
          child: Text(localizedText(context).preferences, style: TextStyle(fontSize: ThemeCustom.textTheme(context).bodyLarge!.fontSize)),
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
          padding: const EdgeInsets.only(top: ThemeCustom.spaceVertical),
          child: SwitchListTile(
            value: startSessionWithShortTask,
            thumbIcon: switchThumbIcon,
            onChanged: (bool newValue) {
              handleStartSessionWithShortTaskChange(newValue);
            },
            title: Text(localizedText(context).startSessionWithShortTask),
            subtitle: Text(localizedText(context).startSessionWithShortTaskDescription),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: ThemeCustom.spaceVertical * 3.75, bottom: ThemeCustom.spaceVertical * 2.5),
          child: Text(localizedText(context).userInformation, style: TextStyle(fontSize: ThemeCustom.textTheme(context).bodyLarge!.fontSize)),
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
                    labelText: localizedText(context).userId,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(ThemeCustom.borderRadiusStandardValue)),
                    contentPadding: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 12.0),
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(AppIcons.copy),
                tooltip: localizedText(context).copy,
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: userId));
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(localizedText(context).copied), behavior: SnackBarBehavior.floating, duration: const Duration(seconds: 2)),
                  );
                },
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: ThemeCustom.spaceVertical * 3.75, bottom: ThemeCustom.spaceVertical * 2.5),
          child: Text(localizedText(context).tools, style: TextStyle(fontSize: ThemeCustom.textTheme(context).bodyLarge!.fontSize)),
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
          padding: const EdgeInsets.only(top: ThemeCustom.spaceVertical * 3.75, bottom: ThemeCustom.spaceVertical * 2.5),
          child: Text(localizedText(context).version, style: TextStyle(fontSize: ThemeCustom.textTheme(context).bodyLarge!.fontSize)),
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
              // BuildInfo contains compile-time constants that are embedded in the code,
              // ensuring the displayed info always matches the running code version.
              String buildInfo = BuildInfo.formattedBuildInfo(utc: false);
              return kDebugMode
                  ? Text("DevMode\n$appName ($packageName)\nv$version build $buildNumber\n$buildInfo", textAlign: TextAlign.center)
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("v$version ($buildNumber)"),
                        const SizedBox(height: 4),
                        Text(
                          buildInfo,
                          style: TextStyle(
                            fontSize: ThemeCustom.textTheme(context).bodySmall!.fontSize,
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    );
            },
          ),
        ),
        if (kDebugMode)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: ThemeCustom.spaceVertical),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FilledButton.tonalIcon(
                  onPressed: () => AppRouter().navigate(const SandboxRoute()),
                  icon: const Icon(AppIcons.debug),
                  label: const Text("Sandbox"),
                ),
                OutlinedButton.icon(
                  onPressed: () => AppRouter().navigate(const Material3DemoRoute()),
                  icon: const Icon(AppIcons.debug),
                  label: const Text("M3 Demo"),
                ),
              ],
            ),
          ),
        Padding(
          padding: const EdgeInsets.only(top: ThemeCustom.spaceVertical * 3.75, bottom: ThemeCustom.spaceVertical * 2.5),
          child: Text(localizedText(context).about, style: TextStyle(fontSize: ThemeCustom.textTheme(context).bodyLarge!.fontSize)),
        ),
        Padding(
          padding: const EdgeInsets.only(left: ThemeCustom.spaceHorizontal * 0.4),
          child: GestureDetector(
            child: Text(localizedText(context).credits, textAlign: TextAlign.center),
            onTap: () {
              final String? url = AppConfig.creditsUrl;
              if (url != null) launchUrl(Uri.parse(url));
            },
          ),
        ),
        // The Flaticon Free License requires this attribution with a link in a visible spot (see THIRD_PARTY_NOTICES.md).
        Padding(
          padding: const EdgeInsets.only(left: ThemeCustom.spaceHorizontal * 0.4, top: ThemeCustom.spaceVertical),
          child: GestureDetector(
            child: Text(localizedText(context).iconsCredits, textAlign: TextAlign.center),
            onTap: () => launchUrl(Uri.parse("https://www.flaticon.com")),
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  void handleThemeModeChange(ThemeMode option) {
    setState(() {
      switch (option) {
        case ThemeMode.system:
          themeMode = ThemeMode.system;
          break;
        case ThemeMode.light:
          themeMode = ThemeMode.light;
          break;
        case ThemeMode.dark:
          themeMode = ThemeMode.dark;
          break;
      }
      ThemeDynamic.instance.updateTheme(color: colorSelected, themeMode: themeMode, materialVersion: materialVersion);
      saveUserSettingsInFS();
    });
  }

  void handleMaterialVersionChange(MaterialVersionOption option) {
    setState(() {
      materialVersion = option == MaterialVersionOption.material3 ? 3 : 2;
      ThemeDynamic.instance.updateTheme(color: colorSelected, themeMode: themeMode, materialVersion: materialVersion);
      saveUserSettingsInFS();
    });
  }

  void handleColorSelect(Color color) {
    if (color != colorSelected) {
      setState(() {
        colorSelected = color;
        ThemeDynamic.instance.updateTheme(color: colorSelected, themeMode: themeMode, materialVersion: materialVersion);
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

  void handleStartSessionWithShortTaskChange(bool newValue) {
    setState(() {
      startSessionWithShortTask = newValue;
      saveUserSettingsInFS();
    });
  }

  void saveUserSettingsInFS() {
    UserRepository().set(
      objects: {
        LoggedUserService().userNotifier.value!.copyWith(
          colorSelected: colorSelected.toARGB32(),
          useLightMode: themeMode == ThemeMode.light ? true : (themeMode == ThemeMode.dark ? false : null),
          materialVersion: materialVersion,
          daysUntilAutomaticDeletionOfFinalizedThings: daysUntilAutomaticDeletionOfFinalizedThings,
          daysUntilPermanentDeletionOfDeletedThings: daysUntilPermanentDeletionOfDeletedThings,
          use24hourFormat: use24hourFormat,
          startSessionWithShortTask: startSessionWithShortTask,
        ),
      },
    );
  }

  // Passed to ProfileScreen.deleteConfirmation. Returns true only if the user
  // confirms in the warning dialog; the account is deleted only on true.
  Future<bool> _confirmDeleteAccount(BuildContext context) async {
    final ColorScheme colorScheme = ThemeCustom.colorScheme(context);
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          icon: Icon(AppIcons.statusWarning, color: colorScheme.error),
          title: Text(localizedText(context).deleteAccountConfirmTitle),
          content: Text(localizedText(context).deleteAccountConfirmMessage),
          actions: [
            TextButton(onPressed: () => Navigator.of(context).pop(false), child: Text(localizedText(context).cancel)),
            FilledButton.icon(
              onPressed: () => Navigator.of(context).pop(true),
              icon: const Icon(AppIcons.delete),
              label: Text(localizedText(context).deleteAccountConfirmButton),
              style: FilledButton.styleFrom(backgroundColor: colorScheme.error, foregroundColor: colorScheme.onError),
            ),
          ],
        );
      },
    );
    return confirmed ?? false;
  }

  void _showColorPickerDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(localizedText(context).color),
          content: SizedBox(
            width: MediaQuery.of(context).size.width > 600 ? 600 : double.maxFinite,
            child: SingleChildScrollView(
              child: Wrap(
                spacing: ThemeCustom.spaceHorizontal,
                runSpacing: ThemeCustom.spaceVertical,
                alignment: WrapAlignment.center,
                children: List<Widget>.generate(ThemeDynamic.colorOptions.length, (int index) {
                  final Color color = ThemeDynamic.colorOptions[index];
                  final bool isSelected = color == colorSelected;
                  final ColorScheme colorScheme = ColorScheme.fromSeed(seedColor: color, brightness: Theme.of(context).brightness);

                  return Theme(
                    data: ThemeData.from(colorScheme: colorScheme, useMaterial3: materialVersion == 3),
                    child: FilledButton.tonal(
                      onPressed: () {
                        handleColorSelect(color);
                        Navigator.of(context).pop();
                      },
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: ThemeCustom.spaceHorizontal, vertical: ThemeCustom.spaceVertical * 0.5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(ThemeCustom.borderRadiusStandardValue),
                          side: isSelected ? BorderSide(color: colorScheme.outline, width: 2) : BorderSide.none,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (isSelected)
                            Padding(
                              padding: const EdgeInsets.only(right: ThemeCustom.spaceHorizontal),
                              child: Icon(AppIcons.selectedIndicator, size: 18, color: colorScheme.onSecondaryContainer),
                            ),
                          Text(ThemeDynamic.colorText[index], style: TextStyle(fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
                        ],
                      ),
                    ),
                  );
                }),
              ),
            ),
          ),
          actions: [TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(localizedText(context).cancel))],
        );
      },
    );
  }
}
