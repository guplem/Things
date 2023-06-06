import "package:flutter/material.dart";
import "package:things/constants.dart";
import "package:things/custom_widgets/data_widget.dart";

class FrequencyData {
  final int repetitionsPerUnit;
  final TimePeriod repetitionsUnit;
  final int waitPerUnit;
  final TimePeriod waitUnit;

  const FrequencyData({
    this.repetitionsPerUnit = 1,
    this.repetitionsUnit = TimePeriod.total,
    this.waitPerUnit = 1,
    this.waitUnit = TimePeriod.day,
  });

  FrequencyData copyWith({
    int? repetitionsPerUnit,
    TimePeriod? repetitionsUnit,
    int? waitPerUnit,
    TimePeriod? waitUnit,
  }) {
    return FrequencyData(
      repetitionsPerUnit: repetitionsPerUnit ?? this.repetitionsPerUnit,
      repetitionsUnit: repetitionsUnit ?? this.repetitionsUnit,
      waitPerUnit: waitPerUnit ?? this.waitPerUnit,
      waitUnit: waitUnit ?? this.waitUnit,
    );
  }

  //equality comparer
  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is FrequencyData && other.repetitionsPerUnit == repetitionsPerUnit && other.repetitionsUnit == repetitionsUnit && other.waitPerUnit == waitPerUnit && other.waitUnit == waitUnit;
  }

  @override
  int get hashCode => repetitionsPerUnit.hashCode ^ repetitionsUnit.hashCode ^ waitPerUnit.hashCode ^ waitUnit.hashCode;
}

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
      children: [
        Row(children: [
          Row(
            children: [
              const Text("Do"), // Localize
              TextField(
                  keyboardType: TextInputType.number,
                  onChanged: frequencyData == null
                      ? null
                      : (String val) {
                          setState(() {
                            frequencyData = frequencyData?.copyWith(repetitionsPerUnit: int.tryParse(val) ?? 1);
                            widget.onUpdate(frequencyData);
                          });
                        }),
              const Text("per"), // Localize
              DropdownButton<TimePeriod>(
                  items: const [
                    DropdownMenuItem(value: TimePeriod.total, child: Text("Total")), // Localize
                    DropdownMenuItem(value: TimePeriod.hour, child: Text("Hour")), // Localize
                    DropdownMenuItem(value: TimePeriod.day, child: Text("Day")), // Localize
                    DropdownMenuItem(value: TimePeriod.week, child: Text("Week")), // Localize
                    DropdownMenuItem(value: TimePeriod.month, child: Text("Month")), // Localize
                    DropdownMenuItem(value: TimePeriod.year, child: Text("Year")), // Localize
                  ],
                  onChanged: frequencyData == null
                      ? null
                      : (TimePeriod? value) {
                          setState(() {
                            frequencyData = frequencyData?.copyWith(repetitionsUnit: value ?? TimePeriod.total);
                            widget.onUpdate(frequencyData);
                          });
                        }),
            ],
          )
        ]),
        Row(
          children: [
            const Text("Wait"), // Localize
            TextField(
                keyboardType: TextInputType.number,
                onChanged: frequencyData == null
                    ? null
                    : (String val) {
                        setState(() {
                          frequencyData = frequencyData?.copyWith(waitPerUnit: int.tryParse(val) ?? 1);
                          widget.onUpdate(frequencyData);
                        });
                      }),
            DropdownButton<TimePeriod>(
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
            const Text("after completing"), // Localize
          ],
        )
      ],
    );
  }
}
