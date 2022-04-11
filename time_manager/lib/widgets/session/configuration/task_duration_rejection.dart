import 'package:flutter/material.dart';
import 'package:time_manager/poy/utils/flutter_shortcuts.dart';
import 'package:time_manager/theme/custom_theme.dart';
import 'package:time_manager/widgets/buttons/elevated_button_custom.dart';
import 'package:time_manager/widgets/tasks/configuration/task_duration_configuration.dart';

class TaskDurationRejection extends StatefulWidget {
  DateTime? initialMinDuration, initialMaxDuration;
  Function(DateTime? newMin, DateTime? newMax) onSave;

  TaskDurationRejection({Key? key, this.initialMinDuration, this.initialMaxDuration, required this.onSave}) : super(key: key);

  @override
  State<TaskDurationRejection> createState() => _TaskDurationRejectionState();
}

class _TaskDurationRejectionState extends State<TaskDurationRejection> {
  late Duration? durationMin, durationMax;

  @override
  void initState() {
    durationMin = widget.initialMinDuration != null ? Duration(milliseconds: widget.initialMinDuration!.millisecondsSinceEpoch) : null;
    durationMax = widget.initialMaxDuration != null ? Duration(milliseconds: widget.initialMaxDuration!.millisecondsSinceEpoch) : null;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        //const SmallTitle("Set a new priority"),
        TaskDurationConfiguration(
          initialValueMax: durationMax,
          initialValueMin: durationMin,
          onSave: (min, max) => setState(() {
            print("NEW DURATION Set in duration configuration: $min and $max");
            durationMin = min;
            durationMax = max;
          }),
        ),
        Row(
          children: [
            const Spacer(),
            Padding(
              padding: CustomTheme.standardHorizontalPadding,
              child: ElevatedButtonCustom(
                  child: const Text("Save"),
                  onPressed: () {
                    widget.onSave(durationMin == null? null : DateTime.fromMillisecondsSinceEpoch(durationMin!.inMilliseconds), durationMax == null? null : DateTime.fromMillisecondsSinceEpoch(durationMax!.inMilliseconds));
                    FlutterShortcuts.pop(context);
                  }),
            ),
          ],
        ),
      ],
    );
  }
}
