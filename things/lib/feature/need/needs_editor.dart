import "package:flutter/material.dart";
import "package:things/custom_widgets/data_widget.dart";
import "package:things/feature/need/need_preview.dart";
import "package:things/feature/need/needs_selector.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/flutter_essentials/library.dart";

class NeedsEditor extends DataWidget<Set<String>?, Set<String>> {
  const NeedsEditor({
    required super.onUpdate,
    required super.initialValue,
    super.key,
  });

  @override
  State<NeedsEditor> createState() => _NeedsEditorState();
}

class _NeedsEditorState extends State<NeedsEditor> {
  Set<String>? needs;

  @override
  void initState() {
    super.initState();
    needs = widget.initialValue;
  }

  @override
  void didUpdateWidget(covariant NeedsEditor oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.initialValue != widget.initialValue) {
      needs = widget.initialValue;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        TextButton.icon(
          label: Text(
            localizedText(context).addNeed,
            softWrap: true,
          ),
          onPressed: needs == null
              ? null
              : () => DataWidget.inPopup(
                    context,
                    title: localizedText(context).selectSomething(localizedText(context).need(2)),
                    editor: NeedsSelector(
                      excludeFromResults: const {},
                      initialValue: needs!,
                      onUpdate: (selectedNeeds) {
                        setState(() {
                          needs = selectedNeeds;
                          widget.onUpdate(selectedNeeds);
                        });
                      },
                    ),
                  ),
          icon: const Icon(Icons.add_circle_rounded),
        ),
        if (needs == null)
          ShimmerEffect.lines(
            enabled: true,
            lines: 1,
            linesHeight: 50,
            randomWidth: false,
            fullyRoundedBorder: false,
          ),
        if (needs != null)
          ...(needs ?? {}).map((String need) {
            return NeedPreview(
              needId: need,
              onDelete: (String needId) {
                needs = needs!.where((element) => element != need).toSet();
                widget.onUpdate(needs!);
              },
            );
          }),
      ],
    );
  }
}
