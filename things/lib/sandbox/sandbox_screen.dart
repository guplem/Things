import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "package:things/feature/dependency/dependencies_editor.dart";
import "package:things/feature/dependency/model/dependency_fs.dart";
import "package:things/router/app_router.gr.dart";
import 'package:things/data_widget.dart';
import "package:things/sandbox/widget_a.dart";
import "package:things/sandbox/widget_b.dart";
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
      // body: Column(
      //   children: [
      //     DependenciesArea(
      //       dependencies: null,
      //       // dependencies: const [
      //       //   DependencyFS(
      //       //     dependent: ThingReference(thingId: "CQ7hfDnveKavYpaZ4yo3", groupId: "Rv4c950ej1T8hJGZLN2Z"),
      //       //     required: ThingReference(thingId: "PyYL2ssMAfNtI4TC5zFD", groupId: "Rv4c950ej1T8hJGZLN2Z"),
      //       //   )
      //       // ],
      //       fieldManages: DependencyManagement.required,
      //       thingId: "CQ7hfDnveKavYpaZ4yo3",
      //       groupId: "Rv4c950ej1T8hJGZLN2Z",
      //       onUpdate: (dependencies) {},
      //     ),
      //     const Card(
      //       child: Text("DEFAULT"),
      //     ),
      //     const CustomCard(
      //       child: Text("CUSTOM"),
      //     ),
      //     const AreaCard(
      //       child: Text("AREA"),
      //     ),
      //     const ElevatedCard(
      //       child: Text("ELEVATED"),
      //     ),
      //     const FilledCard(
      //       child: Text("FILLED"),
      //     ),
      //   ],
      // ),
      body: Column(children: [
        WidgetA(
          onUpdate: (String str) {
            Debug.logDev("STRING RECEIVED = $str");
          },
        ),
        WidgetB(
          onUpdate: (int int) {
            Debug.logDev("INT RECEIVED = $int");
          },
        ),
        DataWidget.displayInCard(
          title: "TITLE",
          editor: WidgetA(
            onUpdate: (String str) {
              Debug.logDev("STRING RECEIVED = $str");
            },
          ),
        ),
        DataWidget.displayInCard(
          title: "TITLE",
          editor: WidgetB(
            onUpdate: (int int) {
              Debug.logDev("INT RECEIVED = $int");
            },
          ),
        ),
      ]),
    );
  }
}
