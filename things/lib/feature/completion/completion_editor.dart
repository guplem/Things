import "package:flutter/material.dart";
import "package:intl/intl.dart";
import "package:things/global/widgets/data_widget.dart";
import "package:things/l10n/wrapper.dart";

class CompletionEditor extends DataWidget<List<DateTime>?, List<DateTime>> {
  final DateTime selectedDate;

  const CompletionEditor({
    super.key,
    required super.initialValue,
    required super.onUpdate,
    required this.selectedDate,
  }) ;

  @override
  State<CompletionEditor> createState() => _CompletionEditorState();
}

class _CompletionEditorState extends State<CompletionEditor> {
  late List<DateTime> dates;

  @override
  void initState() {
    dates = widget.initialValue ?? /* Placeholder */ [];
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ...dates.map((DateTime e) => ListTile(
              title: Text(DateFormat.Hm().format(e.toLocal())),
              trailing: IconButton(icon: const Icon(Icons.remove_circle_rounded), onPressed: () => setState(() {
                dates.remove(e);
                widget.onUpdate(dates);
              })),
              onTap: () {}, // Just to show the hover effect. The remove action should be done by specifically taping on the remove IconButton
            )),
        TextButton.icon(
          icon: const Icon(Icons.add_rounded),
          onPressed: () {
            showTimePicker(
              initialTime: TimeOfDay.fromDateTime(DateTime.now()),
              helpText: localizedText(context).selectCompletionTime,
              context: context,
            ).then((TimeOfDay? selectedTime) {
              if (selectedTime != null) {
                setState(() {
                  dates.add(widget.selectedDate.copyWith(minute: selectedTime.minute, hour: selectedTime.hour));
                  dates.sort();
                  widget.onUpdate(dates);
                });
              }
            });
          },
          label: Text(localizedText(context).add),
        ),
      ],
    );

  }
}
