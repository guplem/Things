import "package:auto_route/auto_route.dart";
import "package:firebase_auth/firebase_auth.dart";
import "package:flutter/material.dart";
import "package:things/custom_widgets/data_widget.dart";
import "package:things/custom_widgets/fields/text_form_field_custom.dart";
import "package:things/feature/auth/logged_user_service.dart";
import "package:things/feature/group/data/group_repository.dart";
import "package:things/feature/group/group_selector.dart";
import "package:things/feature/thing/data/thing_repository.dart";
import "package:things/feature/thing/things_selector.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/router/app_router.dart";
import "package:things/router/app_router.gr.dart";
import "package:things/theme/dynamic_theme.dart";
import "package:things/flutter_essentials/library.dart";

/// A screen to test stuff. Should be protected by the guard/middleware DebugGuard so it is not accessible in production.
@RoutePage()
class SandboxScreen extends StatefulWidget {
  const SandboxScreen({super.key});

  @override
  State<SandboxScreen> createState() => _SandboxScreenState();
}

class _SandboxScreenState extends State<SandboxScreen> {
  late TextEditingController textEditingController;
  String? text;

  @override
  void initState() {
    super.initState();
    textEditingController = TextEditingController();
  }

  @override
  Widget build(BuildContext context) {
    return ScaffoldCustom.scrollable(
      pageTitle: "Sandbox",
      appBar: AppBar(
        title: const Text("Sandbox"),
        actions: [
          OutlinedButton(
            onPressed: () => setState(() => DynamicTheme.instance.updateTheme(color: DynamicTheme.colorOptions.randomElement)),
            child: const Icon(Icons.auto_fix_high_rounded),
          ),
          const Gap.horizontal(),
          IconButton(
            onPressed: DynamicTheme.instance.lastThemeMode == ThemeMode.light ? null : () => setState(() => DynamicTheme.instance.updateTheme(themeMode: ThemeMode.light)),
            icon: const Icon(Icons.light_mode_rounded),
          ),
          IconButton(
            onPressed: DynamicTheme.instance.lastThemeMode == ThemeMode.dark ? null : () => setState(() => DynamicTheme.instance.updateTheme(themeMode: ThemeMode.dark)),
            icon: const Icon(Icons.dark_mode_rounded),
          ),
          IconButton(
            onPressed: DynamicTheme.instance.lastThemeMode == ThemeMode.system ? null : () => setState(() => DynamicTheme.instance.updateTheme(themeMode: ThemeMode.system)),
            icon: const Icon(Icons.brightness_auto_rounded),
          ),
          const Gap.horizontal(),
          OutlinedButton.icon(
            onPressed: () => AppRouter().navigate(const Material3DemoRoute()),
            icon: const Icon(Icons.palette_rounded),
            label: const Text("M3 demo"),
          ),
          const Gap.horizontal(),
        ],
      ),
      bodyBuilder: (BuildContext context, ScrollController scrollController) {
        return SingleChildScrollView(
          controller: scrollController,
          child: SmartPaddingCenterColumn(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Gap.vertical(),

                FilledCard(
                  child: ValueListenableBuilder(
                    valueListenable: LoggedUserService().userNotifier,
                    builder: (context, value, child) {
                      return Column(
                        children: [
                          Text("Logged User: ${value?.displayName ?? value?.email ?? value?.id ?? "null"}"),
                          const Gap.vertical(),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              ElevatedButton.icon(
                                label: const Text("Login"),
                                icon: const Icon(Icons.person_rounded),
                                onPressed: value != null
                                    ? null
                                    : () {
                                        AppRouter().push(AuthRoute(
                                          onResult: (didLogin) {
                                            if (didLogin) {
                                              Debug.logSuccess("Sandbox Authentication successful");
                                            } else {
                                              Debug.log("Sandbox Authentication unsuccessful", messageColor: ColorsConsole.yellow);
                                            }
                                            AppRouter().maybePop();
                                          },
                                        ));
                                      },
                              ),
                              const Gap.horizontal(),
                              ElevatedButton.icon(
                                label: const Text("Logout"),
                                icon: const Icon(Icons.logout_rounded),
                                onPressed: value == null ? null : () => FirebaseAuth.instance.signOut(),
                              ),
                            ],
                          ),
                        ],
                      );
                    },
                  ),
                ),

                const Gap.verticalNewSection(),

                const Card(child: Text("DEFAULT")),
                const CustomCard(child: Text("CUSTOM")),
                const AreaCard(child: Text("AREA")),
                const ElevatedCard(child: Text("ELEVATED")),
                const FilledCard(child: Text("FILLED")),
                TextFormFieldCustom(
                  initialValue: "Test Text Form Field",
                  onUpdate: (newText) => setState(() => text = newText),
                  label: localizedText(context).name,
                ),
                // ...List.generate(50, (index) => const Placeholder(fallbackHeight: 50, fallbackWidth: 200)),
                const Gap.verticalNewSection(),
                ValueListenableBuilder(
                  valueListenable: ThingRepository().dataNotifiers,
                  builder: (context, value, child) {
                    return Text("Loaded Things: ${value.length}");
                  },
                ),
                OutlinedButton(
                  onPressed: () {
                    DataWidget.inPopup(
                      context,
                      title: localizedText(context).selectSomething(localizedText(context).thing(2)),
                      editor: ThingsSelector(
                        // initialValue: const {},
                        // thingIdToExcludeFromResults: const {},
                        onUpdate: (selectedThings) {
                          Debug.logDev("Selected things: $selectedThings");
                        },
                      ),
                    );
                  },
                  child: const Text("Things Selector"),
                ),
                const Gap.verticalNewSection(),

                ValueListenableBuilder(
                  valueListenable: GroupRepository().dataNotifiers,
                  builder: (context, value, child) {
                    return Text("Loaded Groups: ${value.length}");
                  },
                ),
                OutlinedButton(
                  onPressed: () {
                    DataWidget.inPopup(
                      context,
                      title: localizedText(context).selectSomething(localizedText(context).group(1)),
                      editor: GroupSelector(
                        // initialValue: null,
                        // excludeFromResults: const {},
                        onUpdate: (selectedGroup) {
                          Debug.logDev("Selected group: $selectedGroup");
                        },
                      ),
                    );
                  },
                  child: const Text("Group Selector"),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
