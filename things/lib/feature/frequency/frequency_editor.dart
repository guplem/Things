import "package:flutter/material.dart";
import "package:flutter/services.dart";
import "package:things/constants.dart";
import "package:things/custom_widgets/data_widget.dart";
import "package:things/feature/frequency/frequency_data.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";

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
            Text(localizedText(context).doIt),
            const Gap.horizontal(),
            Flexible(
              flex: 1,
              child: TextFormField(
                  initialValue: frequencyData?.repetitions.toString(),
                  keyboardType: TextInputType.number,
                  inputFormatters: <TextInputFormatter>[FilteringTextInputFormatter.digitsOnly],
                  onChanged: frequencyData == null
                      ? null
                      : (String val) {
                          setState(() {
                            frequencyData = frequencyData?.copyWith(repetitions: int.tryParse(val) ?? 1);
                            widget.onUpdate(frequencyData);
                          });
                        }),
            ),
            const Gap.horizontal(),
            Text((frequencyData?.repetitionsUnit == TimePeriod.total ? localizedText(context).timesIn(frequencyData?.repetitions??-1) : localizedText(context).timesPer(frequencyData?.repetitions??-1)).toLowerCase()),
            const Gap.horizontal(),
            Flexible(
              flex: 2,
              child: DropdownButton<TimePeriod>(
                  value: frequencyData?.repetitionsUnit,
                  items: [
                    DropdownMenuItem(value: TimePeriod.total, child: Text(localizedText(context).total)),
                    DropdownMenuItem(value: TimePeriod.hour, child: Text(localizedText(context).hour(1))),
                    DropdownMenuItem(value: TimePeriod.day, child: Text(localizedText(context).day(1))),
                    DropdownMenuItem(value: TimePeriod.week, child: Text(localizedText(context).week(1))),
                    DropdownMenuItem(value: TimePeriod.month, child: Text(localizedText(context).month(1))),
                    DropdownMenuItem(value: TimePeriod.year, child: Text(localizedText(context).year(1))),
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
        if (frequencyData?.repetitions != 1 || frequencyData?.repetitionsUnit != TimePeriod.total)
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(localizedText(context).wait),
              const Gap.horizontal(),
              Flexible(
                flex: 1,
                child: TextFormField(
                    initialValue: frequencyData?.wait.toString(),
                    keyboardType: TextInputType.number,
                    inputFormatters: <TextInputFormatter>[FilteringTextInputFormatter.digitsOnly],
                    onChanged: frequencyData == null
                        ? null
                        : (String val) {
                            setState(() {
                              frequencyData = frequencyData?.copyWith(wait: int.tryParse(val) ?? 1);
                              widget.onUpdate(frequencyData);
                            });
                          }),
              ),
              const Gap.horizontal(),
              Flexible(
                flex: 2,
                child: DropdownButton<TimePeriod>(
                    value: frequencyData?.waitUnit,
                    items: [
                      DropdownMenuItem(value: TimePeriod.minute, child: Text(localizedText(context).minute(frequencyData?.wait ?? -1))),
                      DropdownMenuItem(value: TimePeriod.hour, child: Text(localizedText(context).hour(frequencyData?.wait ?? -1))),
                      DropdownMenuItem(value: TimePeriod.day, child: Text(localizedText(context).day(frequencyData?.wait ?? -1))),
                      DropdownMenuItem(value: TimePeriod.week, child: Text(localizedText(context).week(frequencyData?.wait ?? -1))),
                      DropdownMenuItem(value: TimePeriod.month, child: Text(localizedText(context).month(frequencyData?.wait ?? -1))),
                      DropdownMenuItem(value: TimePeriod.year, child: Text(localizedText(context).year(frequencyData?.wait ?? -1))),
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
              Text(localizedText(context).afterCompleting.toLowerCase()),
            ],
          )
      ],
    );
  }
}
