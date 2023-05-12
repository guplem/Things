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
        children: [
          Container(
            color: Colors.green.withOpacity(0.2),
            child: ActiveThing.yesActiveThing(
                context,
                const ThingFS(
                  name: "Test name of the thing that can be very very long liek this name of the thing that can be very very long liek this",
                  description: "Test description of the thing that can be very very long liek this name of the thing that can be very very long liek this name of the thing that can be very very long liek this",
                  id: "test",
                  groupId: "Rv4c950ej1T8hJGZLN2Z",
                  durationMax: Duration(minutes: 90),
                  durationMin: Duration(minutes: 30),
                  priority: 1,
                )),
          ),
          const Gap.verticalNewSection(),
          const Card(
            child: Text("DEFAULT"),
          ),
          const CustomCard(
            child: Text("CUSTOM"),
          ),
          const AreaCard(
            child: Text("AREA"),
          ),
          const ElevatedCard(
            child: Text("ELEVATED"),
          ),
          const FilledCard(
            child: Text("FILLED"),
          ),
        ],
      ),
    );
  }
}
