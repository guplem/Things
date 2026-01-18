import "package:flutter/material.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/global/widgets/data_widget.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/module/group/data/group_fs.dart";
import "package:things/module/group/data/group_repository.dart";
import "package:things/module/group/group_selector.dart";
import "package:things/router/app_router.dart";
import "package:things/theme/app_icons.dart";
import "package:things/theme/theme_custom.dart";

class GroupSelectedEditor extends DataWidget<String?, String> {
  const GroupSelectedEditor({super.key, required super.onUpdate, required super.initialValue});

  @override
  State<GroupSelectedEditor> createState() => _GroupSelectedEditorState();
}

class _GroupSelectedEditorState extends State<GroupSelectedEditor> {
  String? groupId;

  @override
  void initState() {
    groupId = widget.initialValue;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (groupId != null)
          ValueListenableBuilder<GroupFS?>(
            valueListenable: GroupRepository().get([groupId!]).first,
            builder: (BuildContext context, GroupFS? group, Widget? child) {
              return ShimmerEffect(
                enabled: group == null,
                fill: true,
                child: Text(
                  (group == null ? "Null ${localizedText(context).group(1)}" : group.nameFormatted),
                  style: ThemeCustom.textTheme(context).titleLarge,
                ),
              );
            },
          ),
        if (groupId == null)
          FilledButton(onPressed: openGroupSelector, child: Text(localizedText(context).selectTheMasc(localizedText(context).group(1)))),
        if (groupId != null) IconButton(onPressed: openGroupSelector, icon: const Icon(AppIcons.compare)),
      ],
    );
  }

  void openGroupSelector() {
    DataWidget.inPopup(
      context,
      title: localizedText(context).selectTheMasc(localizedText(context).group(1)),
      editor: (BuildContext dialogContext) => GroupSelector(
        initialValue: groupId,
        excludeFromResults: const {},
        onUpdate: (GroupFS newValue) => setState(() {
          groupId = newValue.id;
          widget.onUpdate(newValue.id!);
          AppRouter().maybePop();
        }),
      ),
    );
  }
}
