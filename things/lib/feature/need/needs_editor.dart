import "package:flutter/material.dart";
import "package:things/custom_widgets/data_widget.dart";
import "package:things/feature/auth/logged_user_service.dart";
import "package:things/feature/need/data/need_fs.dart";
import "package:things/feature/need/data/need_repository.dart";
import "package:things/feature/user/data/user_fs.dart";
import "package:things/theme/theme_custom.dart";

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
    return ValueListenableBuilder<Set<ValueNotifier<NeedFS>>>(
        valueListenable: NeedRepository().dataNotifiers,
        builder: (BuildContext context, Set<ValueNotifier<NeedFS>> allNeeds, Widget? child) {
          return ValueListenableBuilder<UserFS?>(
              valueListenable: LoggedUserService().userNotifier,
              builder: (BuildContext context, UserFS? user, Widget? child) {
                return Wrap(
                  spacing: ThemeCustom.spaceHorizontal,
                  runSpacing: ThemeCustom.spaceVertical,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  alignment: WrapAlignment.center,
                  runAlignment: WrapAlignment.center,
                  children: needsWidgets(allNeeds, needs ?? {}),
                );
              });
        });
  }

  List<Widget> needsWidgets(Set<ValueNotifier<NeedFS>> needNotifiers, Set<String> selectedNeeds) {
    List<ValueNotifier<NeedFS>> needNotifiersSorted = needNotifiers.toList()..sort((a, b) => a.value.name.compareTo(b.value.name));

    return needNotifiersSorted.map((needNotifier) {
      return ValueListenableBuilder(
          valueListenable: needNotifier,
          builder: (context, need, child) {
            return FilterChip(
              selected: selectedNeeds.contains(need.id),
              label: Text(need.name),
              onSelected: (bool state) {
                final newSelectedNeeds = Set<String>.from(selectedNeeds);

                if (state) {
                  newSelectedNeeds.add(need.id!);
                } else {
                  newSelectedNeeds.remove(need.id);
                }

                setState(() {
                  needs = newSelectedNeeds;
                  widget.onUpdate(newSelectedNeeds);
                });
              },
            );
          });
    }).toList();
  }
}
