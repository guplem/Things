import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "package:things/custom_widgets/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/theme/theme.dart";
import "package:things/feature/duration/duration_editor.dart";
import "package:things/flutter_essentials/library.dart";

// TODO: Delete and start using [DurationEditor] instead
class OldDurationSelector extends StatefulWidget {
  final Duration? initialMinDuration;
  final Duration initialMaxDuration;
  final void Function(Duration newMin, Duration newMax) onSave;
  final String title;

  const OldDurationSelector({Key? key, required this.initialMinDuration, required this.initialMaxDuration, required this.onSave, required this.title}) : super(key: key);

  @override
  State<OldDurationSelector> createState() => _OldDurationSelectorState();
}

class _OldDurationSelectorState extends State<OldDurationSelector> {
  late Duration durationMin, durationMax;

  @override
  void initState() {
    durationMin = widget.initialMinDuration ?? widget.initialMaxDuration - const Duration(minutes: 1);
    durationMax = widget.initialMaxDuration;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return ElevatedCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(children: [TitleOfCard(title: widget.title), const Spacer()]),
          DurationEditor(
            emptySelectionAllowed: false,
            initialValueMax: durationMax,
            initialValueMin: durationMin,
            onUpdate: (min, max) => setState(() {
              durationMin = min!;
              durationMax = max!;
            }),
          ),
          Row(
            children: [
              const Spacer(),
              Padding(
                padding: ThemeCustom.paddingHorizontal,
                child: FilledButton(
                    child: Text(localizedText(context).save),
                    onPressed: () {
                      // widget.onSave(DateTime.fromMillisecondsSinceEpoch(durationMin!.inMilliseconds), DateTime.fromMillisecondsSinceEpoch(durationMax.inMilliseconds));
                      widget.onSave(durationMin, durationMax);
                      context.router.pop();
                    }),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
