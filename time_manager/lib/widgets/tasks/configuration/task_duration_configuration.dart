import 'package:amplify_flutter/amplify_flutter.dart';
import 'package:flutter/material.dart';
import 'package:time_manager/widgets/card_custom.dart';
import 'package:time_manager/widgets/outlined_button_custom.dart';
import 'package:time_manager/widgets/section_title.dart';
import 'package:time_manager/widgets/switch_button_custom.dart';

import '../../../models/ModelProvider.dart';

class TaskDurationConfiguration extends StatefulWidget {
  Duration? initialValueMin, initialValueMax;
  Function(Duration? minDuration, Duration? maxDuration) onSave;

  TaskDurationConfiguration({Key? key, required this.initialValueMin, required this.initialValueMax, required this.onSave}) : super(key: key);

  @override
  State<TaskDurationConfiguration> createState() => _TaskDurationConfigurationState();
}

class _TaskDurationConfigurationState extends State<TaskDurationConfiguration> {


  Duration? stateMinDur, stateMaxDur;

  int get minutesInADay => 1440 /*Minutes in a day*/ - 5 /*Safety threshold*/;

  @override
  void initState() {
    stateMinDur = widget.initialValueMin;
    stateMaxDur = widget.initialValueMax;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    //print ("Building duration configuration");

    return CardCustom(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle("Duration"),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              SwitchButtonCustom(child: const Text("< 5 min."), onUpdate: (value) => setNewDuration(min: value? 0 : null, max: value? 5 : null, ), startSelected: isInBetween(0,5)),
              SwitchButtonCustom(child: const Text("< 30 min."), onUpdate: (value) => setNewDuration(min: value? 5 : null, max: value? 30 : null, ), startSelected: isInBetween(5,30)),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              SwitchButtonCustom(child: const Text("< 1:30 hrs."), onUpdate: (value) => setNewDuration(min: value? 30 : null, max: value? 90 : null, ), startSelected: isInBetween(30,90)),
              SwitchButtonCustom(child: const Text("> 1:30hrs."), onUpdate: (value) => setNewDuration(min: value? 90 : null, max: value? minutesInADay : null, ), startSelected: isInBetween(90,minutesInADay)),
            ],
          )
        ],
      ),
    );
  }

  setNewDuration({int? min, int? max}) {

    print("NEW DURATION Set in duration configuration: $min and $max");

    Duration? minDuration;
    if (min != null) {
      minDuration = Duration(minutes: min);
    }

    Duration? maxDuration;
    if (max != null) {
      maxDuration = Duration(minutes: max);
    }

    setState(() {
      stateMinDur = minDuration;
      stateMaxDur = maxDuration;
      widget.onSave(minDuration, maxDuration);
    });

  }

  isInBetween(int min, int max) {
    //print("~~~~~~~~ Evaluating in between $min and $max from... $stateMinDur and $stateMaxDur");

    if (stateMinDur == null) {
      return false;
    }
    if (stateMaxDur == null) {
      return false;
    }
    int initialMin = stateMinDur!.inMinutes;
    int initialMax = stateMaxDur!.inMinutes;
    double average = (initialMax + initialMin) / 2.0;
    bool result = min <= average && average <= max;

    //print ("Evaluation result = $result");
    return result;
  }

}
