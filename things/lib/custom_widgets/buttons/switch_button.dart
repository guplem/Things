import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:things/feature/user/logged_user_provider.dart';
import 'package:things/theme/dynamic_theme.dart';
import 'package:things/theme/theme.dart';

class SwitchButton extends StatefulWidget {
  final bool selected;
  final Widget child;
  final Function(bool)? onUpdate;

  const SwitchButton({Key? key, required this.selected, required this.child, required this.onUpdate}) : super(key: key);

  @override
  State<SwitchButton> createState() => _SwitchButtonState();
}

class _SwitchButtonState extends State<SwitchButton> {
  late bool selected;

  @override
  void initState() {
    selected = widget.selected;
    // print ("Start selected? $widget.startSelected");
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.selected) {
      // TODO: This style of button should be kept and standaried in the "poy" widgets. The widget must be named "FilledButton"
      return ElevatedButton(
        onPressed: widget.onUpdate == null ? null : switchState,
        style: ElevatedButton.styleFrom(
          // Foreground color
          // ignore: deprecated_member_use
          onPrimary: ThemeCustom.colorScheme(context).onPrimary,
          // Background color
          // ignore: deprecated_member_use
          primary: ThemeCustom.colorScheme(context).primary,
        ).copyWith(elevation: ButtonStyleButton.allOrNull(0.0)),
        child: widget.child,
      );
    }
    return DynamicTheme.instance.lastMaterialVersion < 3
        ? OutlinedButton(
            onPressed: widget.onUpdate == null ? null : switchState,
            child: widget.child,
          )
        : ElevatedButton(
            onPressed: widget.onUpdate == null ? null : switchState,
            child: widget.child,
          );
  }

  switchState() {
    setButtonState(!widget.selected);
  }

  setButtonState(bool bool) {
    setState(() {
      selected = bool;
      if (widget.onUpdate != null) widget.onUpdate!(bool);
    });
  }
}
