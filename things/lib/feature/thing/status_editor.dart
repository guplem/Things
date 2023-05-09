import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "package:things/custom_widgets/fields/text_form_field_custom.dart";
import "package:things/data_widget.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/feature/auth/logged_user_provider.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/router/app_router.gr.dart";

enum ThingStatus { delete, complete }

class StatusEditor extends DataWidget {
  final ThingStatus? initialStatus;

  const StatusEditor({Key? key, required this.initialStatus, required Function(ThingStatus newStatus) onUpdate}) : super(key: key, onUpdate: onUpdate);

  @override
  State<StatusEditor> createState() => _ThingCreationEditorState();
}

class _ThingCreationEditorState extends State<StatusEditor> {
  ThingStatus? _selectedOption;

  @override
  void initState() {
    _selectedOption = widget.initialStatus;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        RadioListTile<ThingStatus>(
          title: Text(localizedText(context).markAsCompleted),
          value: ThingStatus.complete,
          groupValue: _selectedOption,
          secondary: const Icon(Icons.check_circle_rounded),
          onChanged: (value) => setState(() {
            _selectedOption = value;
            widget.onUpdate(value);
          }),
        ),
        RadioListTile<ThingStatus>(
          title: Text(localizedText(context).delete),
          // subtitle: Text(localizedText(context).dependenciesAndRequirementsWillBeDeleted),
          value: ThingStatus.delete,
          groupValue: _selectedOption,
          secondary: const Icon(Icons.delete_rounded),
          onChanged: (value) => setState(() {
            _selectedOption = value;
            widget.onUpdate(value);
          }),
        ),
      ],
    );
  }
}
