import 'package:amplify_flutter/amplify_flutter.dart';
import 'package:flutter/material.dart';
import 'package:time_manager/models/ModelProvider.dart';
import 'package:time_manager/poy/full_screen_glass_morphism_dialog.dart';
import 'package:time_manager/poy/utils/flutter_shortcuts.dart';
import 'package:time_manager/theme/custom_theme.dart';
import 'package:time_manager/utils.dart';
import 'package:time_manager/widgets/elevated_button_custom.dart';
import 'package:time_manager/widgets/tasks/configuration/task_priority_configuration.dart';

class task_priority_rejection extends StatefulWidget {
  task_priority_rejection({Key? key, required this.onSave, required this.initialPriority}) : super(key: key);

  double initialPriority;
  Function(double newPriority) onSave;

  @override
  State<task_priority_rejection> createState() => _task_priority_rejectionState();
}

class _task_priority_rejectionState extends State<task_priority_rejection> {
  late double updatedPriority;

  @override
  void initState() {
    updatedPriority = widget.initialPriority;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        //const SmallTitle("Set a new priority"),
        TaskPriorityConfiguration(
          initialValue: updatedPriority,
          onUpdate: (newValue) => setState(() => updatedPriority = newValue),
        ),
        Row(
          children: [
            const Spacer(),
            Padding(
              padding: CustomTheme.standardHorizontalPadding,
              child: ElevatedButtonCustom(
                  child: const Text("Save"),
                  onPressed: () {
                    widget.onSave(updatedPriority);
                    FlutterShortcuts.pop(context);
                  }),
            ),
          ],
        ),
      ],
    );
  }
}
