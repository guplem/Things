import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:things/custom_widgets/scaffold.dart';
import 'package:things/theme/theme.dart';
import 'package:things/widgets/text_form_field_custom.dart';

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
      body: Column(
        children: [
          TextFormFieldCustom(
            controller: textEditingController,
            label: "Label",
          ),
          ElevatedButton(onPressed: () => setState(() => textEditingController.text = "HELLO"), child: const Text("Add text")),
          ElevatedButton(onPressed: () => setState(() => textEditingController.text = ""), child: const Text("Remove text")),
        ],
      ),
    );
  }
}
