import 'package:flutter/material.dart';

class PrioritySlider extends StatefulWidget {
  double initialValue;
  Function(double newValue) onUpdate;

  PrioritySlider({Key? key, required this.initialValue, required this.onUpdate}) : super(key: key);

  @override
  State<PrioritySlider> createState() => _PrioritySliderState();
}

class _PrioritySliderState extends State<PrioritySlider> {
  late double priority;

  get labelOfCurrentPriority {
    if (priority < 1 / 3) {
      return "If possible";
    } else if (priority <= 1 - 1 / 3) {
      return "It must be done";
    } else {
      return "As soon as possible";
    }
  }

  @override
  void initState() {
    priority = widget.initialValue;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // const SectionTitle("Priority"),
          Slider(
            value: priority,
            onChanged: (double value) {
              setState(() {
                priority = value;
                widget.onUpdate(value);
              });
            },
            label: labelOfCurrentPriority,
            min: 0.0,
            max: 1.0,
            divisions: 2,
          ),
        ],
      ),
    );
  }

}
