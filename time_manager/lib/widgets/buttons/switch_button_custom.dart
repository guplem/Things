import 'package:flutter/material.dart';
import 'package:time_manager/widgets/buttons/elevated_button_custom.dart';
import 'package:time_manager/widgets/buttons/outlined_button_custom.dart';

class SwitchButtonCustom extends StatefulWidget {

  bool startSelected;
  Widget? child;
  Function(bool)? onUpdate;

  SwitchButtonCustom({Key? key, required this.startSelected, this.child, this.onUpdate}) : super(key: key);

  @override
  State<SwitchButtonCustom> createState() => _SwitchButtonCustomState();
}

class _SwitchButtonCustomState extends State<SwitchButtonCustom> {


  @override
  void initState() {
     widget.startSelected;
    // print ("Start selected? $widget.startSelected");
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.startSelected) {
      return ElevatedButtonCustom(onPressed: switchState, child: widget.child);
    }
    return OutlinedButtonCustom(onPressed: switchState, child: widget.child);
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
