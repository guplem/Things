import "package:flutter/material.dart";
import "package:intl/intl.dart";
import "package:things/custom_widgets/data_widget.dart";
import "package:things/l10n/wrapper.dart";

class CompletionEditor extends DataWidget {
  final DateTime selectedDate;

  const CompletionEditor({
    Key? key,
    required List<DateTime>? initialValue,
    required Function(List<DateTime> newValue) onUpdate,
    required this.selectedDate,
  }) : super(
          key: key,
          onUpdate: onUpdate,
          initialValue: initialValue,
        );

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
              title: Text(DateFormat.Hm().format(e)),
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

    // return ShimmerEffect(
    //   enabled: widget.initialValue == null,
    //   child: Slider(
    //     value: priority,
    //     onChanged: (double value) {
    //       setState(() {
    //         priority = value;
    //         widget.onUpdate(value);
    //       });
    //     },
    //     label: labelOfCurrentPriority,
    //     min: 0.0,
    //     max: 1.0,
    //     divisions: 2,
    //   ),
    // );
  }
}
