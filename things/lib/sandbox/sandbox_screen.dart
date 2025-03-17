import "package:auto_route/auto_route.dart";
import "package:firebase_auth/firebase_auth.dart";
import "package:flutter/material.dart";
import "package:things/global/widgets/data_widget.dart";
import "package:things/global/widgets/fields/text_form_field_custom.dart";
import "package:things/feature/auth/logged_user_service.dart";
import "package:things/feature/group/data/group_repository.dart";
import "package:things/feature/group/group_selector.dart";
import "package:things/feature/thing/data/thing_repository.dart";
import "package:things/feature/thing/things_selector.dart";
import "package:things/flutter_essentials/widgets/page_layout.dart";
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
  @override
  Widget build(BuildContext context) {
    return PageLayout(
      pageTitle: "Sandbox",
      appBarActions: _appBarActions(),
      tabs: [
        // Main tab
        PageLayoutItem(
          title: "Main Title",
          icon: Icons.home_rounded,
          bodyBuilder: _mainTab,
        ),

        // Repositories tab
        PageLayoutItem(
          title: "Repositories Title",
          icon: Icons.storage_rounded,
          bodyBuilder: _repositoresTab,
        ),
      ],
    );
  }

  List<Widget> _appBarActions() {
    return [
      // Theme color randomizer
      OutlinedButton(
        onPressed: () => setState(() => DynamicTheme.instance.updateTheme(color: DynamicTheme.colorOptions.randomElement)),
        child: const Icon(Icons.auto_fix_high_rounded),
      ),
      const Gap.horizontal(),

      // Theme mode toggles
      _themeModeButton(ThemeMode.light, Icons.light_mode_rounded),
      _themeModeButton(ThemeMode.dark, Icons.dark_mode_rounded),
      _themeModeButton(ThemeMode.system, Icons.brightness_auto_rounded),

      const Gap.horizontal(),

      // Navigation to M3 demo
      OutlinedButton.icon(
        onPressed: () => AppRouter().navigate(const Material3DemoRoute()),
        icon: const Icon(Icons.palette_rounded),
        label: const Text("M3 demo"),
      ),
      const Gap.horizontal(),
    ];
  }

  Widget _themeModeButton(ThemeMode mode, IconData icon) {
    return IconButton(
      onPressed: DynamicTheme.instance.lastThemeMode == mode ? null : () => setState(() => DynamicTheme.instance.updateTheme(themeMode: mode)),
      icon: Icon(icon),
    );
  }

  /// Build the main tab content
  Widget _mainTab(BuildContext context, ScrollController scrollController) {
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
                            onPressed: value != null ? null : _handleLogin,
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
            // Cards
            const Card(child: Text("DEFAULT")),
            const CustomCard(child: Text("CUSTOM")),
            const AreaCard(child: Text("AREA")),
            const ElevatedCard(child: Text("ELEVATED")),
            const FilledCard(child: Text("FILLED")),
          ],
        ),
      ),
    );
  }

  /// Build the repositories tab content
  Widget _repositoresTab(BuildContext context, ScrollController scrollController) {
    return SingleChildScrollView(
      controller: scrollController,
      child: SmartPaddingCenterColumn(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Gap.verticalNewSection(),
            const FilledCard(
              child: Padding(
                padding: EdgeInsets.all(16.0),
                child: Text("Repository Demo", style: TextStyle(fontSize: 24)),
              ),
            ),
            const Gap.verticalNewSection(),
            _thingsRepositorySection(),
            const Gap.verticalNewSection(),
            _groupsRepositorySection(),
          ],
        ),
      ),
    );
  }

  /// Handle the login process
  void _handleLogin() {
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
  }

  /// Build the things repository section
  Widget _thingsRepositorySection() {
    return Column(
      children: [
        ValueListenableBuilder(
          valueListenable: ThingRepository().getAllLoaded,
          builder: (context, value, child) {
            return Text("Loaded Things: ${value.length}");
          },
        ),
        OutlinedButton(
          onPressed: () => DataWidget.inPopup(
            context,
            title: localizedText(context).selectSomething(localizedText(context).thing(2)),
            editor: ThingsSelector(
              onUpdate: (selectedThings) {
                Debug.logDev("Selected things: $selectedThings");
              },
            ),
          ),
          child: const Text("Things Selector"),
        ),
      ],
    );
  }

  /// Build the groups repository section
  Widget _groupsRepositorySection() {
    return Column(
      children: [
        ValueListenableBuilder(
          valueListenable: GroupRepository().getAllLoaded,
          builder: (context, value, child) {
            return Text("Loaded Groups: ${value.length}");
          },
        ),
        OutlinedButton(
          onPressed: () => DataWidget.inPopup(
            context,
            title: localizedText(context).selectSomething(localizedText(context).group(1)),
            editor: GroupSelector(
              onUpdate: (selectedGroup) {
                Debug.logDev("Selected group: $selectedGroup");
              },
            ),
          ),
          child: const Text("Group Selector"),
        ),
      ],
    );
  }
}
