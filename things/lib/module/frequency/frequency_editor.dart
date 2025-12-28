import "package:flutter/material.dart";
import "package:flutter/services.dart";
import "package:intl/intl.dart";
import "package:things/global/languages_values.dart";
import "package:things/global/time_period_enum.dart";
import "package:things/global/widgets/data_widget.dart";
import "package:things/module/frequency/frequency_data.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/theme/app_icons.dart";
import "package:things/theme/theme_custom.dart";

class FrequencyEditor extends DataWidget<FrequencyData?, FrequencyData?> {
  const FrequencyEditor({super.key, required super.initialValue, required super.onUpdate});

  @override
  State<FrequencyEditor> createState() => _FrequencyEditorState();
}

class _FrequencyEditorState extends State<FrequencyEditor> {
  late FrequencyData? frequencyData;
  bool _hasUserEdited = false;
  late TextEditingController _repetitionsController;
  late TextEditingController _waitController;

  @override
  void initState() {
    super.initState();
    frequencyData = widget.initialValue?.copyWith();
    _repetitionsController = TextEditingController(text: frequencyData?.repetitions.toString());
    _waitController = TextEditingController(text: frequencyData?.wait.toString());
  }

  @override
  void dispose() {
    _repetitionsController.dispose();
    _waitController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant FrequencyEditor oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (!_hasUserEdited && oldWidget.initialValue != widget.initialValue) {
      frequencyData = widget.initialValue?.copyWith();
      _repetitionsController.text = frequencyData?.repetitions.toString() ?? "";
      _waitController.text = frequencyData?.wait.toString() ?? "";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(localizedText(context).doIt),
            const Gap.horizontal(),
            if (frequencyData?.repetitionsUnit != TimePeriod.anyTime)
              Flexible(
                flex: 1,
                child: TextFormField(
                  controller: _repetitionsController,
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
                            _hasUserEdited = true;
                          });
                        },
                ),
              ),
            if (frequencyData?.repetitionsUnit != TimePeriod.anyTime) const Gap.horizontal(),
            if (frequencyData?.repetitionsUnit != TimePeriod.anyTime)
              Text(
                (frequencyData?.repetitionsUnit == TimePeriod.total
                        ? localizedText(context).timesIn(frequencyData?.repetitions ?? -1)
                        : localizedText(context).timesEvery(frequencyData?.repetitions ?? -1))
                    .toLowerCase(),
              ),
            if (frequencyData?.repetitionsUnit != TimePeriod.anyTime) const Gap.horizontal(),
            Flexible(
              flex: 2,
              child: DropdownButton<TimePeriod>(
                value: frequencyData?.repetitionsUnit,
                items: [
                  DropdownMenuItem(value: TimePeriod.anyTime, child: Text(localizedText(context).anyTime)),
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
                          _hasUserEdited = true;
                        });
                      },
              ),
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
                  controller: _waitController,
                  keyboardType: TextInputType.number,
                  inputFormatters: <TextInputFormatter>[FilteringTextInputFormatter.digitsOnly],
                  onChanged: frequencyData == null
                      ? null
                      : (String val) {
                          setState(() {
                            frequencyData = frequencyData?.copyWith(wait: int.tryParse(val) ?? 1);
                            widget.onUpdate(frequencyData);
                            _hasUserEdited = true;
                          });
                        },
                ),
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
                            _hasUserEdited = true;
                          });
                        },
                ),
              ),
              const Gap.horizontal(),
              Text(localizedText(context).afterCompleting.toLowerCase()),
            ],
          ),
        const Gap.verticalNewSection(),
        Flexible(child: Text(getFrequencyExplanation(context, frequencyData))),
        const Padding(padding: ThemeCustom.paddingVertical, child: Divider()),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              (frequencyData?.repetitionsUnit == TimePeriod.total) ? localizedText(context).shouldBeCompletedBefore : localizedText(context).until,
            ),
            const Gap.horizontal(),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextButton(
                  onPressed: () =>
                      showDatePicker(
                        initialDate: frequencyData?.finishDate ?? DateTime.now(),
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 365 * 10)),
                        helpText: localizedText(context).selectEndDate,
                        context: context,
                      ).then((DateTime? selected) {
                        if (selected != null) {
                          DateTime date = frequencyData?.finishDate?.toLocal() ?? DateTime(0, 0, 0, 0, 0, 0, 0, 0); // So it is at 00:00
                          setState(() {
                            frequencyData = frequencyData?.copyWith(
                              finishDate: date.copyWith(year: selected.year, month: selected.month, day: selected.day),
                            );
                            _hasUserEdited = true;
                            widget.onUpdate(frequencyData);
                          });
                        }
                      }),
                  child: Text(
                    frequencyData?.finishDate == null
                        ? localizedText(context).setDate
                        : DateFormat.yMMMd().format(frequencyData!.finishDate!.toLocal()),
                  ),
                ),
                if (frequencyData?.finishDate != null)
                  TextButton(
                    onPressed: () =>
                        showTimePicker(
                          initialTime: TimeOfDay.fromDateTime(frequencyData!.finishDate!),
                          helpText: localizedText(context).selectEndTime,
                          context: context,
                        ).then((TimeOfDay? selected) {
                          if (selected != null) {
                            setState(() {
                              frequencyData = frequencyData?.copyWith(
                                finishDate: frequencyData!.finishDate!.toLocal().copyWith(hour: selected.hour, minute: selected.minute),
                              );
                              _hasUserEdited = true;
                              widget.onUpdate(frequencyData);
                            });
                          }
                        }),
                    child: Text(DateFormat.Hm().format(frequencyData!.finishDate!.toLocal())),
                  ),
                if (frequencyData?.finishDate != null)
                  IconButton(
                    onPressed: () => setState(() {
                      frequencyData = frequencyData?.copyWith(finishDate: null);
                      widget.onUpdate(frequencyData);
                      _hasUserEdited = true;
                    }),
                    icon: const Icon(AppIcons.remove),
                  ),
              ],
            ),
          ],
        ),
      ],
    );
  }

  String getFrequencyExplanation(BuildContext context, FrequencyData? frequencyData) {
    if (frequencyData == null || frequencyData.repetitions <= 0) {
      return "";
    }

    String countStr;
    switch (frequencyData.waitUnit) {
      case TimePeriod.minute:
        int count = 60 * frequencyData.wait;
        countStr = "($count${localizedText(context).secondsShort(count)})";
        break;
      case TimePeriod.hour:
        int count = 60 * frequencyData.wait;
        countStr = "($count ${localizedText(context).minuteShort(count)})";
        break;
      case TimePeriod.day:
        int count = 24 * frequencyData.wait;
        countStr = "($count ${localizedText(context).hoursShort(count)})";
        break;
      case TimePeriod.week:
        int count = 7 * frequencyData.wait;
        countStr = "($count ${localizedText(context).day(count)})";
        break;
      case TimePeriod.month:
        int count = 30 * frequencyData.wait;
        countStr = "($count~ ${localizedText(context).day(count)})";
        break;
      case TimePeriod.year:
        int count = 365 * frequencyData.wait;
        countStr = "($count~ ${localizedText(context).day(count)})";
        break;
      default:
        countStr = "";
        break;
    }

    String lc = currentLocaleString(context);
    if (lc == spanish || lc == catalan || lc == galician || lc == basque) {
      return "Se recomendará para hacer ${(frequencyData.repetitionsUnit == TimePeriod.anyTime ? frequencyData.repetitionsUnitString(context, automaticPlurals: false) : "${frequencyData.repetitions} veces${frequencyData.repetitionsUnit == TimePeriod.total ? "" : " cada ${frequencyData.repetitionsUnitString(context, automaticPlurals: false)} de calendario"}")}, esperando ${frequencyData.wait} ${frequencyData.waitUnitString(context, automaticPlurals: true)} $countStr tras cada realización.";
    } else {
      return "Will be recommended to do ${(frequencyData.repetitionsUnit == TimePeriod.anyTime ? frequencyData.repetitionsUnitString(context, automaticPlurals: false) : "${frequencyData.repetitions} times${frequencyData.repetitionsUnit == TimePeriod.total ? "" : " every calendar ${frequencyData.repetitionsUnitString(context, automaticPlurals: false)}"}")}, waiting ${frequencyData.wait} full ${frequencyData.waitUnitString(context, automaticPlurals: true)} $countStr after each completion.";
    }
  }
}
