import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "package:things/custom_widgets/data_widget.dart";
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
                ValueListenableBuilder(
                  valueListenable: ThingRepository().dataNotifiers,
                  builder: (context, value, child) {
                    return Text("Loaded Things: ${value.length}");
                  },
                ),

                // DependencyPreview(onDelete: () {}, thingToDisplay: const ThingRef(thingId: "sNhBmelj24MYO4VE6JUR", groupId: "W19DILHbmBMNaneA89oM")),
                const Gap.verticalNewSection(),
                const Card(child: Text("DEFAULT")),
                const CustomCard(child: Text("CUSTOM")),
                const AreaCard(child: Text("AREA")),
                const ElevatedCard(child: Text("ELEVATED")),
                const FilledCard(child: Text("FILLED")),
                // TextFormFieldCustom(
                //   initialValue: "ABC",
                //   onUpdate: (newText) => setState(() => text = newText),
                //   label: localizedText(context).name,
                // ),
                // ...List.generate(50, (index) => const Placeholder(fallbackHeight: 50, fallbackWidth: 200)),
                // Container(color: Colors.red, child: ThingsSearchBar()),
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
