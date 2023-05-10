import "package:auto_route/auto_route.dart";
import "package:flutter/material.dart";
import "package:things/custom_widgets/fields/text_form_field_custom.dart";
import "package:things/data_widget.dart";
import "package:things/feature/thing/model/thing_fs.dart";
import "package:things/feature/auth/logged_user_provider.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/router/app_router.gr.dart";
import "package:things/theme/dynamic_theme.dart";

enum ThingStatus { delete, complete }

class StatusEditor extends DataWidget {
  final ThingStatus? initialStatus;
  final bool disableCompleteOption, disableDeleteOption, allowDeselectComplete, allowDeselectDelete;

  const StatusEditor({Key? key, required this.initialStatus, required Function(ThingStatus? newStatus) onUpdate, this.disableCompleteOption = false, this.disableDeleteOption = false, this.allowDeselectComplete = true, this.allowDeselectDelete = true}) : super(key: key, onUpdate: onUpdate);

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
    Debug.logDev("widget.initialStatus: ${widget.initialStatus}");
    return Column(
      children: <Widget>[
        if (!widget.disableCompleteOption) RadioListTile<ThingStatus>(
          title: Text(localizedText(context).markAsCompleted),
          value: ThingStatus.complete,
          toggleable: widget.allowDeselectComplete,
          groupValue: _selectedOption,
          secondary: Icon(Icons.check_circle_rounded, color: _selectedOption == ThingStatus.complete ? Theme.of(context).colorScheme.primary : null),
          onChanged: (value) => setState(() {
            _selectedOption = value;
            widget.onUpdate(value);
          }),
        ),
        if (!widget.disableDeleteOption) RadioListTile<ThingStatus>(
          title: Text(localizedText(context).delete),
          // subtitle: Text(localizedText(context).dependenciesAndRequirementsWillBeDeleted),
          value: ThingStatus.delete,
          toggleable: widget.allowDeselectDelete,
          groupValue: _selectedOption,
          secondary: Icon(Icons.delete_rounded, color: _selectedOption == ThingStatus.delete ? Theme.of(context).colorScheme.error : null),
          onChanged: (value) => setState(() {
            _selectedOption = value;
            widget.onUpdate(value);
          }),
        ),
      ],
    );
  }
}
