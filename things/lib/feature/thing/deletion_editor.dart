import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "package:things/custom_widgets/fields/text_form_field_custom.dart";
import "package:things/data_widget.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/feature/auth/logged_user_provider.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/router/app_router.gr.dart";

class DeletionEditor extends DataWidget {
  final bool? initialValue;

  const DeletionEditor({Key? key, required this.initialValue, required Function(bool newValue) onUpdate}) : super(key: key, onUpdate: onUpdate);

  @override
  State<DeletionEditor> createState() => _ThingCreationEditorState();
}

class _ThingCreationEditorState extends State<DeletionEditor> {
  late bool deleted;

  @override
  void initState() {
    deleted = widget.initialValue ?? false;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return ShimmerEffect(
      enabled: widget.initialValue == null,
      fill: true,
      child: ListTile(
          title: Text(localizedText(context).delete),
          subtitle: Text(localizedText(context).dependenciesAndRequirementsWillBeDeleted),
          // WaitingForUpdate: use SwitchListTile with thumbIcon when it is available https://github.com/flutter/flutter/issues/118616
          trailing: Tooltip(
            message: deleted? localizedText(context).restore : localizedText(context).delete,
            child: Switch(
              thumbIcon: MaterialStateProperty.resolveWith<Icon>((states) {
                return states.contains(MaterialState.selected) ? const Icon(Icons.delete_outline_rounded) : const Icon(Icons.close_rounded);
              }),
              value: deleted,
              onChanged: (bool value) {
                setState(() {
                  deleted = value;
                  widget.onUpdate(value);
                });
              },
            ),
          )),
    );
  }
}
