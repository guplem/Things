import "package:flutter/material.dart";
import "package:flutter/services.dart";
import "package:things/constants.dart";
import "package:things/custom_widgets/data_widget.dart";
import "package:things/feature/frequency/frequency_data.dart";
import "package:things/flutter_essentials/widgets/gap.dart";

class FrequencyEditor extends DataWidget {
  const FrequencyEditor({
    Key? key,
    required FrequencyData? initialValue,
    required Function(FrequencyData? newValue) onUpdate,
  }) : super(
          key: key,
          onUpdate: onUpdate,
          initialValue: initialValue,
        );

  @override
  State<FrequencyEditor> createState() => _FrequencyEditorState();
}

class _FrequencyEditorState extends State<FrequencyEditor> {
  late FrequencyData? frequencyData;

  @override
  void initState() {
    frequencyData = widget.initialValue;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Do"), // Localize
            const Gap.horizontal(),
            Flexible(
              flex: 1,
              child: TextFormField(
                  initialValue: frequencyData?.repetitionsPerUnit.toString(),
                  keyboardType: TextInputType.number,
                  inputFormatters: <TextInputFormatter>[FilteringTextInputFormatter.digitsOnly],
                  onChanged: frequencyData == null
                      ? null
                      : (String val) {
                          setState(() {
                            frequencyData = frequencyData?.copyWith(repetitionsPerUnit: int.tryParse(val) ?? 1);
                            widget.onUpdate(frequencyData);
                          });
                        }),
            ),
            const Gap.horizontal(),
            const Text("per"), // Localize
            const Gap.horizontal(),
            Flexible(
              flex: 2,
              child: DropdownButton<TimePeriod>(
                  value: frequencyData?.repetitionsUnit,
                  items: const [
                    DropdownMenuItem(value: TimePeriod.total, child: Text("Total")), // Localize
                    DropdownMenuItem(value: TimePeriod.hour, child: Text("Hours")), // Localize
                    DropdownMenuItem(value: TimePeriod.day, child: Text("Days")), // Localize
                    DropdownMenuItem(value: TimePeriod.week, child: Text("Weeks")), // Localize
                    DropdownMenuItem(value: TimePeriod.month, child: Text("Months")), // Localize
                    DropdownMenuItem(value: TimePeriod.year, child: Text("Years")), // Localize
                  ],
                  onChanged: frequencyData == null
                      ? null
                      : (TimePeriod? value) {
                          setState(() {
                            frequencyData = frequencyData?.copyWith(repetitionsUnit: value ?? TimePeriod.total);
                            widget.onUpdate(frequencyData);
                          });
                        }),
            ),
          ],
        ),
        if (frequencyData?.repetitionsPerUnit != 1 || frequencyData?.repetitionsUnit != TimePeriod.total)
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("Wait"), // Localize
              const Gap.horizontal(),
              Flexible(
                flex: 1,
                child: TextFormField(

                    initialValue: frequencyData?.waitPerUnit.toString(),
                    keyboardType: TextInputType.number,
                    inputFormatters: <TextInputFormatter>[FilteringTextInputFormatter.digitsOnly],
                    onChanged: frequencyData == null
                        ? null
                        : (String val) {
                            setState(() {
                              frequencyData = frequencyData?.copyWith(waitPerUnit: int.tryParse(val) ?? 1);
                              widget.onUpdate(frequencyData);
                            });
                          }),
              ),
              const Gap.horizontal(),
              Flexible(
                flex: 2,
                child: DropdownButton<TimePeriod>(
                    value: frequencyData?.waitUnit,
                    items: const [
                      DropdownMenuItem(value: TimePeriod.minute, child: Text("Minutes")), // Localize
                      DropdownMenuItem(value: TimePeriod.hour, child: Text("Hours")), // Localize
                      DropdownMenuItem(value: TimePeriod.day, child: Text("Days")), // Localize
                      DropdownMenuItem(value: TimePeriod.week, child: Text("Weeks")), // Localize
                      DropdownMenuItem(value: TimePeriod.month, child: Text("Months")), // Localize
                      DropdownMenuItem(value: TimePeriod.year, child: Text("Years")), // Localize
                    ],
                    onChanged: frequencyData == null
                        ? null
                        : (TimePeriod? value) {
                            setState(() {
                              frequencyData = frequencyData?.copyWith(waitUnit: value ?? TimePeriod.total);
                              widget.onUpdate(frequencyData);
                            });
                          }),
              ),
              const Gap.horizontal(),
              const Text("after completing"), // Localize
            ],
          )
      ],
    );
  }
}
