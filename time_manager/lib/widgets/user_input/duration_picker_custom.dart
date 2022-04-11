import 'package:duration_picker/duration_picker.dart';
import 'package:flutter/material.dart';
import 'package:time_manager/theme/custom_theme.dart';
import 'package:time_manager/widgets/buttons/elevated_button_custom.dart';
import 'package:time_manager/widgets/buttons/outlined_button_custom.dart';
import 'package:time_manager/widgets/cards/card_custom.dart';
import 'package:time_manager/widgets/texts/section_title.dart';

class DurationPickerCustom extends StatefulWidget {
  Duration initialDuration;
  Function(Duration newDuration) onSave;
  Function() onCancel;
  String title;

  DurationPickerCustom({Key? key, required this.onSave, required this.initialDuration, required this.onCancel, required this.title}) : super(key: key);

  @override
  State<DurationPickerCustom> createState() => _DurationPickerCustomState();
}

class _DurationPickerCustomState extends State<DurationPickerCustom> {
  late Duration _duration;

  @override
  void initState() {
    _duration = widget.initialDuration;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: CustomTheme.standardHorizontalPadding,
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: const EdgeInsets.only(top: CustomTheme.standardSeparation /*, right: CustomTheme.standardSeparation*/),
              child: IconButton(
                padding: EdgeInsets.zero, // To remove the default padding
                constraints: const BoxConstraints(), // To remove the default padding
                icon: const Icon(Icons.close),
                onPressed: () => widget.onCancel(),
              ),
            ),
          ),
          const Spacer(flex: 1),
          CardCustom(
              child: Padding(
                padding: CustomTheme.standardHorizontalPadding,
                child: Column(
            children: [
              SectionTitle(widget.title),
                const SizedBox(height: CustomTheme.standardSeparation),
                DurationPicker(
                  duration: _duration,
                  baseUnit: BaseUnit.minute,
                  onChange: (val) {
                    setState(() => _duration = val);
                  },
                  snapToMins: 5,
                ),
                Wrap(
                  spacing: CustomTheme.standardSeparation,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  runAlignment: WrapAlignment.center,
                  children: [
                    OutlinedButtonCustom(child: const Text("5 min."), onPressed: () => {widget.onSave(const Duration(minutes: 5))}),
                    OutlinedButtonCustom(child: const Text("15 min."), onPressed: () => {widget.onSave(const Duration(minutes: 15))}),
                    OutlinedButtonCustom(child: const Text("30 min."), onPressed: () => {widget.onSave(const Duration(minutes: 30))}),
                    OutlinedButtonCustom(child: const Text("1 hrs."), onPressed: () => {widget.onSave(const Duration(hours: 1))}),
                  ],
                ),
                const SizedBox(
                  height: CustomTheme.standardSeparation * 2,
                ),
                ElevatedButtonCustom(
                  child: const Text("Save"),
                  onPressed: () => widget.onSave(_duration),
                ),
            ],
          ),
              )),
          const Spacer(flex: 2),
        ],
      ),
    );
  }
}
