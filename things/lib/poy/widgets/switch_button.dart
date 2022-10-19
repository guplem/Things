import 'package:flutter/material.dart';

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
      return ElevatedButton(onPressed: switchState, child: widget.child);
    }
    return OutlinedButton(onPressed: switchState, child: widget.child);
  }

  switchState() {
    setButtonState(!widget.startSelected);
  }

  setButtonState(bool bool) {
    setState(() {
      widget.startSelected = bool;
      if (widget.onUpdate != null) {
        // print ("Updating switch button!");
        widget.onUpdate!(bool);
      } else {
        print ("WARNING: On update is null");
      }
    });
  }


}
