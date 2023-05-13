import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "package:things/RFPS.dart";
import "package:things/feature/auth/logged_user_provider.dart";
import "package:things/feature/hub/active_thing.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/router/app_router.gr.dart";
import "package:things/theme/dynamic_theme.dart";
import "package:things/flutter_essentials/library.dart";

/// A screen to test stuff. Should be protected by the guard/middleware DebugGuard so it is not accessible in production.
@RoutePage()
class SandboxScreen extends StatefulWidget {
  const SandboxScreen({Key? key}) : super(key: key);

  @override
  State<SandboxScreen> createState() => _SandboxScreenState();
}

class _SandboxScreenState extends State<SandboxScreen> {
  late TextEditingController textEditingController;

  @override
  void initState() {
    super.initState();
    textEditingController = TextEditingController();
  }

  @override
  Widget build(BuildContext context) {
    return ScaffoldCustom(
      pageTitle: "Sandbox",
      appBar: AppBar(
        title: const Text("Sandbox"),
        actions: [
          OutlinedButton(
            onPressed: () => setState(() => DynamicTheme.instance.updateTheme(color: DynamicTheme.colorOptions.randomElement())),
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
            onPressed: () => context.router.push(const Material3DemoRoute()),
            icon: const Icon(Icons.palette_rounded),
            label: const Text("M3 demo"),
          ),
          const Gap.horizontal(),
        ],
      ),
      body: Column(
        children: const [
          Gap.verticalNewSection(),
          Card(
            child: Text("DEFAULT"),
          ),
          CustomCard(
            child: Text("CUSTOM"),
          ),
          AreaCard(
            child: Text("AREA"),
          ),
          ElevatedCard(
            child: Text("ELEVATED"),
          ),
          FilledCard(
            child: Text("FILLED"),
          ),
        ],
      ),
    );
  }
}
