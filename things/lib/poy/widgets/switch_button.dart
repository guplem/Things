import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:things/providers/logged_user_provider.dart';

class SwitchButton extends StatefulWidget {
  bool startSelected;
  Widget child;
  Function(bool) onUpdate;

  SwitchButton({Key? key, required this.startSelected, required this.child, required this.onUpdate}) : super(key: key);

  @override
  State<SwitchButton> createState() => _SwitchButtonState();
}

class _SwitchButtonState extends State<SwitchButton> {
  @override
  void initState() {
    widget.startSelected;
    // print ("Start selected? $widget.startSelected");
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.startSelected) {
      // TODO: This style of button should be kept and standaried in the "poy" widgets. The widget must be named "FilledButton"
      return ElevatedButton(
        onPressed: switchState,
        style: ElevatedButton.styleFrom(
          // Foreground color
          // ignore: deprecated_member_use
          onPrimary: Theme.of(context).colorScheme.onPrimary,
          // Background color
          // ignore: deprecated_member_use
          primary: Theme.of(context).colorScheme.primary,
        ).copyWith(elevation: ButtonStyleButton.allOrNull(0.0)),
        child: widget.child,
      );
    }
    return Provider.of<LoggedUserProvider>(context, listen: true).user.materialVersion < 3 ? OutlinedButton(onPressed: switchState, child: widget.child) : ElevatedButton(onPressed: switchState, child: widget.child);
  }

  switchState() {
    setButtonState(!widget.startSelected);
  }

  setButtonState(bool bool) {
    setState(() {
      widget.startSelected = bool;
      if (widget.onUpdate != null) {
        // print ("Updating switch button!");
        widget.onUpdate(bool);
      } else {
        print("WARNING: On update is null");
      }
    });
  }
}
