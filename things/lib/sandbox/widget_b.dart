import "package:flutter/material.dart";
import "package:things/data_widget.dart";

class WidgetB extends DataWidget {
  const WidgetB({
    super.key,
    required Function(int) onUpdate,
    required int initialValue,
  }) : super(
          onUpdate: onUpdate,
          initialValue: initialValue,
        );

  @override
  State<WidgetB> createState() => _WidgetAState();
}

class _WidgetAState extends State<WidgetB> {
  void handleUpdate(int number) {
    widget.onUpdate(number);
  }

  @override
  Widget build(BuildContext context) {
    // build WidgetA
    return FilledButton(
      onPressed: () => handleUpdate(123),
      child: const Text("Widget B (int)"),
    );
  }
}
