import "package:auto_route/auto_route.dart";
import "package:cloud_firestore/cloud_firestore.dart";
import "package:flutter/material.dart";
import "package:things/data_widget.dart";
import "package:things/feature/group/group_selector.dart";
import "package:things/feature/group/model/group_fs.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/flutter_essentials/widgets/gap.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/theme/theme.dart";
import "package:things/router/app_router.gr.dart";

class GroupSelectedEditor extends DataWidget {
  const GroupSelectedEditor({Key? key, required Function(String newGroup) onUpdate, required String? initialValue}) : super(key: key, initialValue: initialValue, onUpdate: onUpdate);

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
          FutureBuilder<GroupFS?>(
              future: GroupFS.groupFuture(groupId: groupId!),
              builder: (context, snapshot) {
                GroupFS? group = snapshot.data;
                return ShimmerEffect(
                  enabled: group == null,
                  fill: true,
                  child: Text(
                      group?.name?.capitalizeFirstLetter() ??
                          (group?.description ??
                              (group == null
                                  ? "Null ${localizedText(context).group(1)}"
                                  : "${localizedText(context).group(1)} ${localizedText(context).withoutName.toLowerCase()} ${localizedText(context).nor} ${localizedText(context).description.toLowerCase()}")),
                      style: ThemeCustom.textTheme(context).titleLarge),
                );
              }),
        if (groupId == null)
          FilledButton(
            onPressed: openGroupSelector,
            child: Text(localizedText(context).selectA(localizedText(context).group(1))),
          ),
        if (groupId != null) IconButton(onPressed: openGroupSelector, icon: const Icon(Icons.compare_arrows_rounded)),
      ],
    );
  }

  void openGroupSelector() {
    DataWidget.inPopup(
      context,
      title: localizedText(context).selectA(localizedText(context).group(1)),
      editor: GroupSelector(
        initialValue: groupId,
        excludeFromResults: const {},
        onUpdate: (newValue) => setState(() {
          groupId = newValue.id;
          widget.onUpdate(newValue.id);
        }),
      ),
    );
  }
}
