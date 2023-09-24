import "package:flutter/material.dart";
import "package:flutter/services.dart";
import "package:intl/intl.dart";
import "package:things/constants.dart";
import "package:things/custom_widgets/data_widget.dart";
import "package:things/feature/frequency/frequency_data.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/theme/theme_custom.dart";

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
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  validator: (String? value) {
                    if (value == null || value.isEmpty || int.tryParse(value) == null || int.tryParse(value)! <= 0) {
                      return localizedText(context).mustBeGreaterThan(0);
                    }
                    return null;
                  },
                  onChanged: frequencyData == null
                      ? null
                      : (String val) {
                          setState(() {
                            int reps = int.tryParse(val) ?? 1;
                            frequencyData = frequencyData?.copyWith(repetitions: reps > 0 ? reps : 1);
                            widget.onUpdate(frequencyData);
                          });
                        }),
            ),
            const Gap.horizontal(),
            Text((frequencyData?.repetitionsUnit == TimePeriod.total ? localizedText(context).timesIn(frequencyData?.repetitions ?? -1) : localizedText(context).timesEvery(frequencyData?.repetitions ?? -1)).toLowerCase()),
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
                      DropdownMenuItem(value: TimePeriod.minute, child: Text("${localizedText(context).minute(frequencyData?.wait ?? -1)} (60${localizedText(context).secondsShort(60)})")),
                      DropdownMenuItem(value: TimePeriod.hour, child: Text("${localizedText(context).hour(frequencyData?.wait ?? -1)} (60 ${localizedText(context).minuteShort(60)})")),
                      DropdownMenuItem(value: TimePeriod.day, child: Text("${localizedText(context).day(frequencyData?.wait ?? -1)} (24 ${localizedText(context).hoursShort(24)})")),
                      DropdownMenuItem(value: TimePeriod.week, child: Text("${localizedText(context).week(frequencyData?.wait ?? -1)} (7 ${localizedText(context).day(7)})")),
                      DropdownMenuItem(value: TimePeriod.month, child: Text("${localizedText(context).month(frequencyData?.wait ?? -1)} (30~ ${localizedText(context).day(30)})")),
                      DropdownMenuItem(value: TimePeriod.year, child: Text("${localizedText(context).year(frequencyData?.wait ?? -1)} (365~ ${localizedText(context).day(365)})")),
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
          ),
        const Gap.verticalNewSection(),
        Flexible(child: Text(getFrequencyExplanation(context, frequencyData))),
        const Padding(
          padding: ThemeCustom.paddingVertical,
          child: Divider(),
        ),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text((frequencyData?.repetitionsUnit == TimePeriod.total) ? localizedText(context).shouldBeCompletedBefore : localizedText(context).until),
            const Gap.horizontal(),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextButton(
                    onPressed: () => showDatePicker(
                          initialDate: frequencyData?.finishDate ?? DateTime.now(),
                          firstDate: DateTime.now(),
                          // TimeOfDay.fromDateTime(DateTime.now().add(UserFS.getRemainingSessionTime(user: LoggedUserProvider.instance.user))),
                          lastDate: DateTime.now().add(const Duration(days: 365 * 10)),
                          helpText: localizedText(context).selectEndDate,
                          context: context,
                        ).then((DateTime? selected) {
                          if (selected != null) {
                            setState(() {
                              frequencyData = frequencyData?.copyWithFinishDate(selected.copyWith(hour: frequencyData?.finishDate?.hour, minute: frequencyData?.finishDate?.minute));
                              widget.onUpdate(frequencyData);
                            });
                          }
                        }),
                    child: Text(frequencyData?.finishDate == null ? localizedText(context).setDate : DateFormat.yMMMd().format(frequencyData!.finishDate!))),
                if (frequencyData?.finishDate != null)
                  TextButton(
                      onPressed: () => showTimePicker(
                            initialTime: TimeOfDay.fromDateTime(DateTime.now()),
                            helpText: localizedText(context).selectEndTime,
                            context: context,
                          ).then((TimeOfDay? selected) {
                            if (selected != null) {
                              setState(() {
                                frequencyData = frequencyData?.copyWithFinishDate(frequencyData?.finishDate?.copyWith(hour: selected.hour, minute: selected.minute));
                                widget.onUpdate(frequencyData);
                              });
                            }
                          }),
                      child: Text(DateFormat.Hm().format(frequencyData!.finishDate!))),
                if (frequencyData?.finishDate != null)
                  IconButton(
                      onPressed: () => setState(() {
                            frequencyData = frequencyData?.copyWithFinishDate(null);
                            widget.onUpdate(frequencyData);
                          }),
                      icon: const Icon(Icons.remove_circle_rounded))
              ],
            ),
          ],
        ),
      ],
    );
  }

  String getFrequencyExplanation(BuildContext context, FrequencyData? frequencyData) {
    if (frequencyData == null || frequencyData.repetitions <= 0 || frequencyData.repetitionsUnit == TimePeriod.total) {
      return "";
    }

    String lc = currentLocaleString(context);
    if (lc == spanish || lc == catalan || lc == galician || lc == basque) {
      return "Se recomendará para hacer ${frequencyData.repetitions} veces cada ${frequencyData.repetitionsUnitString(context, automaticPlurals: false)} de calendario, esperando ${frequencyData.wait} ${frequencyData.waitUnitString(context, automaticPlurals: true)} tras cada realización.";
    } else {
      return "Will be recommended to do ${frequencyData.repetitions} times every calendar ${frequencyData.repetitionsUnitString(context, automaticPlurals: false)}, waiting ${frequencyData.wait} full ${frequencyData.waitUnitString(context, automaticPlurals: true)} after each completion.";
    }
  }
}
