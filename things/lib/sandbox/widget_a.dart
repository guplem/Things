import "package:flutter/material.dart";
import "package:things/data_widget.dart";

class WidgetA extends DataWidget {
  const WidgetA({
    Key? key,
    required Function(String) onUpdate,
    required String initialValue,
  }) : super(
          key: key,
          onUpdate: onUpdate,
          initialValue: initialValue,
        );

  @override
  State<WidgetA> createState() => _WidgetAState();
}

class _WidgetAState extends State<WidgetA> {
  void handleUpdate(String str) {
    widget.onUpdate(str);
  }

  @override
  Widget build(BuildContext context) {
    // build WidgetA
    return FilledButton(
      onPressed: () => handleUpdate("Lorem ipsum"),
      child: const Text("Widget A (string)"),
    );
  }
}
