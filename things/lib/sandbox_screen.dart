import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:things/custom_widgets/cards/card.dart';
import 'package:things/custom_widgets/scaffold.dart';
import 'package:things/feature/duration/duration_field.dart';
import 'package:things/router/app_router.gr.dart';
import 'package:things/theme/theme.dart';
import 'package:things/widgets/gap.dart';
import 'package:things/widgets/shimmer.dart';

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
            onPressed: () => context.router.push(const Material3DemoRoute()),
            icon: const Icon(Icons.tips_and_updates_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          CardCustom(child: ShimmerEffect(enabled: true, child: Container(height: 150, width: 250, color: Colors.black))),
          const Gap.vertical(),
          ShimmerEffect.lines(enabled: true, lines: 5),
          const Gap.vertical(),
          DurationField(
            initialValueMin: null,
            initialValueMax: null,
            onUpdate: ((newValueMin, newValueMax) {}),
          ),
          const Gap.vertical(),
          FilledButton(onPressed: () => setState(() => textEditingController.text = "HELLO"), child: const Text("Add text")),
          const Gap.vertical(),
          FilledButton(onPressed: () => setState(() => textEditingController.text = ""), child: const Text("Remove text")),
          DurationField(
            initialValueMin: const Duration(minutes: 15),
            initialValueMax: const Duration(minutes: 45),
            onUpdate: ((newValueMin, newValueMax) {}),
          ),
        ],
      ),
    );
  }
}
