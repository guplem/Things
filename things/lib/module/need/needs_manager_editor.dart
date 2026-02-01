import "package:flutter/material.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/global/widgets/data_widget.dart";
import "package:things/global/widgets/fields/text_form_field_custom.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/module/need/data/need_definition.dart";
import "package:things/module/thing/data/thing_fs.dart";
import "package:things/module/thing/data/thing_repository.dart";
import "package:things/theme/app_icons.dart";
import "package:things/theme/theme_custom.dart";

/// Editor for managing Need definitions in a Group.
///
/// Allows creating, renaming, and deleting Needs with usage count display.
class NeedsManagerEditor extends DataWidget<Set<NeedDefinition>?, Set<NeedDefinition>> {
  const NeedsManagerEditor({required super.onUpdate, required super.initialValue, required this.groupId, super.key});

  /// The Group ID for calculating Need usage counts.
  final String groupId;

  @override
  State<NeedsManagerEditor> createState() => _NeedsManagerEditorState();
}

class _NeedsManagerEditorState extends State<NeedsManagerEditor> {
  Set<NeedDefinition>? needs;
  bool _hasUserEdited = false;
  bool _isCreatingNeed = false;
  String? _newNeedName;
  String? _editingNeedId;
  String? _editingNeedName;

  @override
  void initState() {
    super.initState();
    needs = widget.initialValue != null ? Set<NeedDefinition>.from(widget.initialValue!) : null;
  }

  @override
  void didUpdateWidget(covariant NeedsManagerEditor oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (!_hasUserEdited && oldWidget.initialValue != widget.initialValue) {
      needs = widget.initialValue != null ? Set<NeedDefinition>.from(widget.initialValue!) : null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final Set<NeedDefinition> currentNeeds = needs ?? <NeedDefinition>{};

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (currentNeeds.isEmpty && !_isCreatingNeed)
          Text(
            localizedText(context).noNeedsInGroup,
            style: ThemeCustom.textTheme(context).bodyMedium?.copyWith(color: ThemeCustom.colorScheme(context).onSurfaceVariant),
          ),
        if (currentNeeds.isNotEmpty) ..._buildNeedsList(currentNeeds),
        const Gap.vertical(),
        if (_isCreatingNeed)
          _buildNewNeedInput()
        else
          Center(
            child: TextButton.icon(
              icon: const Icon(AppIcons.add),
              label: Text(localizedText(context).addNeed),
              onPressed: () => setState(() => _isCreatingNeed = true),
            ),
          ),
      ],
    );
  }

  List<Widget> _buildNeedsList(Set<NeedDefinition> currentNeeds) {
    // Sort needs by name
    final List<NeedDefinition> sortedNeeds = currentNeeds.toList()
      ..sort((NeedDefinition a, NeedDefinition b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

    return sortedNeeds.map((NeedDefinition need) {
      final int usageCount = _getUsageCount(need.id);
      final bool isEditing = _editingNeedId == need.id;

      if (isEditing) {
        return _buildEditNeedRow(need);
      }

      return FilledCard(
        child: ListTile(
          title: Text(need.nameFormatted),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              // Usage count badge
              Chip(label: Text(localizedText(context).thingsCount(usageCount), style: ThemeCustom.textTheme(context).labelSmall)),
              const Gap.horizontal(),
              // Edit button
              IconButton(
                icon: const Icon(AppIcons.edit),
                tooltip: localizedText(context).edit,
                onPressed: () => setState(() {
                  _editingNeedId = need.id;
                  _editingNeedName = need.name;
                }),
              ),
              // Delete button
              IconButton(
                icon: const Icon(AppIcons.delete),
                tooltip: localizedText(context).delete,
                onPressed: () => _confirmDeleteNeed(need, usageCount),
              ),
            ],
          ),
        ),
      );
    }).toList();
  }

  Widget _buildEditNeedRow(NeedDefinition need) {
    return OutlinedCard(
      child: Row(
        children: <Widget>[
          Expanded(
            child: TextFormFieldCustom(
              initialValue: need.name,
              autofocus: true,
              label: localizedText(context).name,
              onUpdate: (String? text) => _editingNeedName = text,
            ),
          ),
          const Gap.horizontal(),
          IconButton(
            icon: const Icon(AppIcons.close),
            tooltip: localizedText(context).cancel,
            onPressed: () => setState(() {
              _editingNeedId = null;
              _editingNeedName = null;
            }),
          ),
          IconButton(icon: const Icon(AppIcons.check), tooltip: localizedText(context).save, onPressed: () => _saveNeedEdit(need)),
        ],
      ),
    );
  }

  Widget _buildNewNeedInput() {
    return Row(
      children: <Widget>[
        Expanded(
          child: TextFormFieldCustom(
            initialValue: null,
            autofocus: true,
            label: localizedText(context).name,
            onUpdate: (String? text) => _newNeedName = text,
          ),
        ),
        const Gap.horizontal(),
        IconButton(
          icon: const Icon(AppIcons.close),
          tooltip: localizedText(context).cancel,
          onPressed: () => setState(() {
            _isCreatingNeed = false;
            _newNeedName = null;
          }),
        ),
        IconButton(icon: const Icon(AppIcons.check), tooltip: localizedText(context).save, onPressed: _createNewNeed),
      ],
    );
  }

  void _createNewNeed() {
    final String? trimmedName = _newNeedName?.trimAndSetNullIfEmpty;
    if (trimmedName == null) {
      setState(() {
        _isCreatingNeed = false;
        _newNeedName = null;
      });
      return;
    }

    // Check if a Need with this name already exists (normalized matching)
    final Set<NeedDefinition> currentNeeds = needs ?? <NeedDefinition>{};
    final bool exists = currentNeeds.any(
      (NeedDefinition need) => NeedDefinition.normalizeForMatching(need.name) == NeedDefinition.normalizeForMatching(trimmedName),
    );

    if (exists) {
      // Show error - need already exists
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(localizedText(context).needAlreadyExists)));
      return;
    }

    // Create a new NeedDefinition
    final NeedDefinition newNeed = NeedDefinition(name: trimmedName);
    final Set<NeedDefinition> updatedNeeds = <NeedDefinition>{...currentNeeds, newNeed};

    setState(() {
      needs = updatedNeeds;
      _hasUserEdited = true;
      _isCreatingNeed = false;
      _newNeedName = null;
    });
    widget.onUpdate(updatedNeeds);
  }

  void _saveNeedEdit(NeedDefinition need) {
    final String? trimmedName = _editingNeedName?.trimAndSetNullIfEmpty;
    if (trimmedName == null || trimmedName == need.name) {
      setState(() {
        _editingNeedId = null;
        _editingNeedName = null;
      });
      return;
    }

    // Check if another Need with this name already exists
    final Set<NeedDefinition> currentNeeds = needs ?? <NeedDefinition>{};
    final bool exists = currentNeeds.any(
      (NeedDefinition n) => n.id != need.id && NeedDefinition.normalizeForMatching(n.name) == NeedDefinition.normalizeForMatching(trimmedName),
    );

    if (exists) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(localizedText(context).needAlreadyExists)));
      return;
    }

    // Update the Need
    final NeedDefinition updatedNeed = NeedDefinition(id: need.id, name: trimmedName);
    final Set<NeedDefinition> updatedNeeds = currentNeeds.map((NeedDefinition n) => n.id == need.id ? updatedNeed : n).toSet();

    setState(() {
      needs = updatedNeeds;
      _hasUserEdited = true;
      _editingNeedId = null;
      _editingNeedName = null;
    });
    widget.onUpdate(updatedNeeds);
  }

  void _confirmDeleteNeed(NeedDefinition need, int usageCount) {
    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: Text(localizedText(context).warning),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(localizedText(context).deleteNeedConfirmation(need.nameFormatted)),
            if (usageCount > 0) ...<Widget>[
              const Gap.vertical(),
              Text(localizedText(context).needUsedByThings(usageCount), style: TextStyle(color: ThemeCustom.colorScheme(context).error)),
            ],
          ],
        ),
        actions: <Widget>[
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(), child: Text(localizedText(context).cancel)),
          FilledButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              _deleteNeed(need);
            },
            child: Text(localizedText(context).delete),
          ),
        ],
      ),
    );
  }

  void _deleteNeed(NeedDefinition need) {
    final Set<NeedDefinition> currentNeeds = needs ?? <NeedDefinition>{};
    final Set<NeedDefinition> updatedNeeds = currentNeeds.where((NeedDefinition n) => n.id != need.id).toSet();

    setState(() {
      needs = updatedNeeds;
      _hasUserEdited = true;
    });
    widget.onUpdate(updatedNeeds);
  }

  /// Calculates the usage count for a Need.
  ///
  /// Usage count = number of Things that:
  /// 1. Belong to this Group
  /// 2. Require this Need
  /// 3. Are not deleted
  /// 4. Are not fully finished
  int _getUsageCount(String needId) {
    final Set<ThingFS> allThings = ThingRepository().rawData;
    final DateTime now = DateTime.now();

    return allThings.where((ThingFS thing) {
      return thing.groupId == widget.groupId && thing.needs.contains(needId) && !thing.deleted(date: now) && !thing.fullyFinished(date: now);
    }).length;
  }
}
