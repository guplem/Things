import 'package:flutter/material.dart';

class PrioritySelector extends StatefulWidget {
  double initialValue;
  Function(double newValue) onUpdate;

  PrioritySelector({Key? key, required this.initialValue, required this.onUpdate}) : super(key: key);

  @override
  State<PrioritySelector> createState() => _PrioritySelectorState();
}

class _PrioritySelectorState extends State<PrioritySelector> {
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
