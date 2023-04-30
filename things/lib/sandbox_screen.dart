import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "package:things/feature/dependency/dependencies_field.dart";
import "package:things/feature/dependency/model/dependency_fs.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/router/app_router.gr.dart";
import "package:things/theme/dynamic_theme.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/theme/theme.dart";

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
          IconButton(
            onPressed: () {
              DynamicTheme.instance.updateTheme(themeMode: ThemeMode.light);
            },
            icon: const Icon(Icons.light_mode_rounded),
          ),
          IconButton(
            onPressed: () {
              DynamicTheme.instance.updateTheme(themeMode: ThemeMode.dark);
            },
            icon: const Icon(Icons.dark_mode_rounded),
          ),
          const Gap.horizontal(),
          IconButton(
            onPressed: () => context.router.push(const Material3DemoRoute()),
            icon: const Icon(Icons.tips_and_updates_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          DependenciesField(
            originalDependencies: const [
              DependencyFS(
                dependentId: "CQ7hfDnveKavYpaZ4yo3",
                dependentGroupId: "Rv4c950ej1T8hJGZLN2Z",
                requiredId: "PyYL2ssMAfNtI4TC5zFD",
                requiredGroupId: "Rv4c950ej1T8hJGZLN2Z",
              )
            ],
            fieldManages: DependencyManagement.required,
            originalThing: const ThingFS(groupId: "Rv4c950ej1T8hJGZLN2Z", id: "CQ7hfDnveKavYpaZ4yo3"),
            onUpdate: (dependencies) {},
          ),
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
