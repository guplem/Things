import 'package:duration_picker/duration_picker.dart';
import 'package:flutter/material.dart';
import 'package:time_manager/poy/utils/flutter_shortcuts.dart';
import 'package:time_manager/theme/custom_theme.dart';
import 'package:time_manager/widgets/elevated_button_custom.dart';
import 'package:time_manager/widgets/outlined_button_custom.dart';

class DurationPickerCustom extends StatefulWidget {

  Duration initialDuration;
  Function(Duration newDuration) onSave;
  Function() onCancel;

  DurationPickerCustom({Key? key, required this.onSave, required this.initialDuration, required this.onCancel}) : super(key: key);

  @override
  State<DurationPickerCustom> createState() => _DurationPickerCustomState();
}

class _DurationPickerCustomState extends State<DurationPickerCustom> {

  Duration _duration = const Duration(hours: 0, minutes: 0);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: CustomTheme.standardHorizontalPadding,
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: const EdgeInsets.only(top: CustomTheme.standardSeparation/*, right: CustomTheme.standardSeparation*/),
              child: IconButton(
                padding: EdgeInsets.zero, // To remove the default padding
                constraints: const BoxConstraints(), // To remove the default padding
                icon: const Icon(Icons.close),
                onPressed: () => widget.onCancel(),
              ),
            ),
          ),
          const Spacer(),
          DurationPicker(
            duration: _duration,
            baseUnit: BaseUnit.minute,
            onChange: (val) {
              setState(() => _duration = val);
            },
            snapToMins: 5,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
            // OutlinedButtonCustom(child: const Text("5 min."), onPressed: () => {setState(()=> _duration = const Duration(minutes: 5))}),
            // OutlinedButtonCustom(child: const Text("30 min."), onPressed: () => {setState(()=> _duration = const Duration(minutes: 30))}),
            // OutlinedButtonCustom(child: const Text("1 hrs."), onPressed: () => {setState(()=> _duration = const Duration(hours: 1))}),
              OutlinedButtonCustom(child: const Text("5 min."), onPressed: () => {widget.onSave(const Duration(minutes: 5))}),
              OutlinedButtonCustom(child: const Text("30 min."), onPressed: () => {widget.onSave(const Duration(minutes: 30))}),
              OutlinedButtonCustom(child: const Text("1 hrs."), onPressed: () => {widget.onSave(const Duration(hours: 1))}),
            ],),
          const SizedBox(height: CustomTheme.standardSeparation *2,),
          ElevatedButtonCustom(
            child: const Text("Save"),
            onPressed: () => widget.onSave(_duration),
          ),
          const Spacer(),
        ],
      ),
    );
  }
}
