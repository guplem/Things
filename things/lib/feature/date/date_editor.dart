import "package:flutter/material.dart";
import "package:intl/intl.dart";
import "package:things/custom_widgets/data_widget.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";

class DateEditor extends DataWidget {
  const DateEditor({
    Key? key,
    required DateTime? initialValue,
    required Function(DateTime? newValue) onUpdate,
  }) : super(
          key: key,
          onUpdate: onUpdate,
          initialValue: initialValue,
        );

  @override
  State<DateEditor> createState() => _DateEditorState();
}

class _DateEditorState extends State<DateEditor> {
  late DateTime? date;

  @override
  void initState() {
    date = widget.initialValue;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      TextButton(
          onPressed: () => showDatePicker(
                initialDate: date ?? DateTime.now(),
                firstDate: DateTime.now(),
                // TimeOfDay.fromDateTime(DateTime.now().add(UserFS.getRemainingSessionTime(user: LoggedUserProvider.instance.user))),
                lastDate: DateTime.now().add(const Duration(days: 365 * 10)),
                helpText: localizedText(context).selectStartDate,
                context: context,
              ).then((DateTime? selected) {
                if (selected != null) {
                  setState(() {
                    date = selected.copyWith(hour: date?.hour, minute: date?.minute);
                    widget.onUpdate(date);
                  });
                }
              }),
          child: Text(date == null ? localizedText(context).setDate : DateFormat.yMMMd().format(date!))),
      const Gap.horizontal(),
      if (date != null)
        TextButton(
            onPressed: () => showTimePicker(
                  initialTime: TimeOfDay.fromDateTime(DateTime.now()), // TimeOfDay.fromDateTime(DateTime.now().add(UserFS.getRemainingSessionTime(user: LoggedUserProvider.instance.user))),
                  helpText: localizedText(context).selectStartTime,
                  context: context,
                ).then((TimeOfDay? selected) {
                  if (selected != null) {
                    setState(() {
                      date = (date ?? DateTime.now()).copyWith(hour: selected.hour, minute: selected.minute);
                      widget.onUpdate(date);
                    });
                  }
                }),
            child: Text(DateFormat.Hm().format(date!))),
      const Spacer(),
      if (date != null)
        IconButton(
            onPressed: () => setState(() {
                  date = null;
                  widget.onUpdate(date);
                }),
            icon: const Icon(Icons.remove_circle_rounded)),
    ]);
  }
}
