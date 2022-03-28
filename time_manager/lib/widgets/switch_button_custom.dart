import 'package:flutter/material.dart';
import 'package:time_manager/widgets/elevated_button_custom.dart';
import 'package:time_manager/widgets/outlined_button_custom.dart';

class SwitchButtonCustom extends StatefulWidget {

  bool startSelected;
  Widget? child;
  Function(bool)? onUpdate;

  SwitchButtonCustom({Key? key, required this.startSelected, this.child, this.onUpdate}) : super(key: key);

  @override
  State<SwitchButtonCustom> createState() => _SwitchButtonCustomState();
}

class _SwitchButtonCustomState extends State<SwitchButtonCustom> {

  late bool isSelected;

  @override
  void initState() {
    isSelected = widget.startSelected;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    if (isSelected) {
      return ElevatedButtonCustom(onPressed: switchState, child: widget.child);
    }
    return OutlinedButtonCustom(onPressed: switchState, child: widget.child);
  }

  switchState() {
    setButtonState(!isSelected);
  }

  void setButtonState(bool bool) {
    setState(() {
      isSelected = bool;
      if (widget.onUpdate != null) {
        widget.onUpdate!(isSelected);
      }
    });
  }


}
