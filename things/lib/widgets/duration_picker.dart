import 'package:flutter/material.dart';
import 'package:things/poy/widgets/switch_button.dart';
import 'package:things/widgets/title_of_card.dart';

class DurationPicker extends StatefulWidget {
  static int get minutesInADay => 1440 /*Minutes in a day*/ - 5 /*Safety threshold*/;

  Duration? initialValueMin, initialValueMax;
  Function(Duration? minDuration, Duration? maxDuration) onUpdate;

  DurationPicker({Key? key, required this.initialValueMin, required this.initialValueMax, required this.onUpdate}) : super(key: key);

  @override
  State<DurationPicker> createState() => _DurationPickerState();
}

class _DurationPickerState extends State<DurationPicker> {


  Duration? stateMinDur, stateMaxDur;

  @override
  void initState() {
    stateMinDur = widget.initialValueMin;
    stateMaxDur = widget.initialValueMax;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    //print ("Building duration configuration");

    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const TitleOfCard(title: "Duration"),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              SwitchButton(child: const Text("< 5 min."), onUpdate: (value) => setNewDuration(min: value? 0 : null, max: value? 5 : null, ), startSelected: isInBetween(0,5)),
              SwitchButton(child: const Text("< 30 min."), onUpdate: (value) => setNewDuration(min: value? 5 : null, max: value? 30 : null, ), startSelected: isInBetween(5,30)),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              SwitchButton(child: const Text("< 1:30 hrs."), onUpdate: (value) => setNewDuration(min: value? 30 : null, max: value? 90 : null, ), startSelected: isInBetween(30,90)),
              SwitchButton(child: const Text("> 1:30hrs."), onUpdate: (value) => setNewDuration(min: value? 90 : null, max: value? DurationPicker.minutesInADay : null, ), startSelected: isInBetween(90,DurationPicker.minutesInADay)),
            ],
          )
        ],
      ),
    );
  }

  void setNewDuration({int? min, int? max}) {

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
      widget.onUpdate(minDuration, maxDuration);
    });

  }

  bool isInBetween(int min, int max) {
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
