import "package:flutter/material.dart";
import "package:things/data/firestore_document.dart";
import "package:things/global/widgets/data_widget.dart";
import "package:things/feature/auth/logged_user_service.dart";
import "package:things/feature/need/data/need_fs.dart";
import "package:things/feature/need/data/need_repository.dart";
import "package:things/feature/user/data/user_fs.dart";
import "package:things/l10n/wrapper.dart";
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
  bool _hasUserEdited = false; // new flag to track user modification

  @override
  void initState() {
    super.initState();
    needs = widget.initialValue != null ? Set<String>.from(widget.initialValue!) : null;
  }

  @override
  void didUpdateWidget(covariant NeedsEditor oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (!_hasUserEdited && oldWidget.initialValue != widget.initialValue) {
      needs = widget.initialValue != null ? Set<String>.from(widget.initialValue!) : null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
        valueListenable: NeedRepository().getAllLoaded,
        builder: (BuildContext context, Set<ValueNotifier<NeedFS?>> allNeeds, Widget? child) {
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

  List<Widget> needsWidgets(Set<ValueNotifier<NeedFS?>> needNotifiers, Set<String> selectedNeeds) {
    List<ValueNotifier<NeedFS?>> needNotifiersSorted = needNotifiers.toList()
      ..sort((a, b) {
        if (a.value == null && b.value == null) return 0;
        if (a.value == null) return 1;
        if (b.value == null) return -1;
        return a.value!.name.compareTo(b.value!.name);
      });

    return needNotifiersSorted.map((needNotifier) {
      return ValueListenableBuilder(
          valueListenable: needNotifier,
          builder: (context, need, child) {
            return FilterChip(
              selected: selectedNeeds.contains(need.idSafe),
              label: Text(need?.name ?? localizedText(context).loading(localizedText(context).need)),
              onSelected: (bool state) {
                final newSelectedNeeds = Set<String>.from(selectedNeeds);

                if (state) {
                  newSelectedNeeds.add(need.idSafe);
                } else {
                  newSelectedNeeds.remove(need.idSafe);
                }

                setState(() {
                  needs = newSelectedNeeds;
                  _hasUserEdited = true;
                  widget.onUpdate(newSelectedNeeds);
                });
              },
            );
          });
    }).toList();
  }
}
