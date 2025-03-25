import "package:flutter/material.dart";
import "package:things/global/widgets/data_widget.dart";
import "package:things/l10n/wrapper.dart";

enum Status { delete, complete }

class StatusEditor extends DataWidget<Status?, Status?> {
  final bool disableCompleteOption, disableDeleteOption, allowDeselectComplete, allowDeselectDelete;

  const StatusEditor({
    super.key,
    required super.initialValue,
    required super.onUpdate,
    this.disableCompleteOption = false,
    this.disableDeleteOption = false,
    this.allowDeselectComplete = true,
    this.allowDeselectDelete = true,
  });

  @override
  State<StatusEditor> createState() => _StatusEditorState();
}

class _StatusEditorState extends State<StatusEditor> {
  Status? _selectedOption;
  bool _hasUserEdited = false;

  @override
  void initState() {
    _selectedOption = widget.initialValue;
    super.initState();
  }

  @override
  void didUpdateWidget(covariant StatusEditor oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (!_hasUserEdited && oldWidget.initialValue != widget.initialValue) {
      _selectedOption = widget.initialValue;
    }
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
              _hasUserEdited = true;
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
              _hasUserEdited = true;
            }),
          ),
      ],
    );
  }
}
