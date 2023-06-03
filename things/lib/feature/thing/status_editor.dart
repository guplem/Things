import "package:flutter/material.dart";
import "package:things/custom_widgets/data_widget.dart";
import "package:things/l10n/wrapper.dart";

enum Status { delete, complete }

class StatusEditor extends DataWidget {
  final bool disableCompleteOption, disableDeleteOption, allowDeselectComplete, allowDeselectDelete;

  const StatusEditor({
    Key? key,
    required Status? initialValue,
    required Function(Status? newStatus) onUpdate,
    this.disableCompleteOption = false,
    this.disableDeleteOption = false,
    this.allowDeselectComplete = true,
    this.allowDeselectDelete = true,
  }) : super(
          key: key,
          onUpdate: onUpdate,
          initialValue: initialValue,
        );

  @override
  State<StatusEditor> createState() => _ThingCreationEditorState();
}

class _ThingCreationEditorState extends State<StatusEditor> {
  Status? _selectedOption;

  @override
  void initState() {
    _selectedOption = widget.initialValue;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        if (!widget.disableCompleteOption)
          RadioListTile<Status>(
            title: Text(localizedText(context).markAsCompleted),
            value: Status.complete,
            toggleable: widget.allowDeselectComplete,
            groupValue: _selectedOption,
            secondary: Icon(Icons.check_circle_rounded, color: _selectedOption == Status.complete ? Theme.of(context).colorScheme.primary : null),
            onChanged: (value) => setState(() {
              _selectedOption = value;
              widget.onUpdate(value);
            }),
          ),
        if (!widget.disableDeleteOption)
          RadioListTile<Status>(
            title: Text(localizedText(context).delete),
            // subtitle: Text(localizedText(context).dependenciesAndRequirementsWillBeDeleted),
            value: Status.delete,
            toggleable: widget.allowDeselectDelete,
            groupValue: _selectedOption,
            secondary: Icon(Icons.delete_rounded, color: _selectedOption == Status.delete ? Theme.of(context).colorScheme.error : null),
            onChanged: (value) => setState(() {
              _selectedOption = value;
              widget.onUpdate(value);
            }),
          ),
      ],
    );
  }
}
