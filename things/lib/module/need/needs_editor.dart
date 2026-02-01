import "package:flutter/material.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/global/widgets/data_widget.dart";
import "package:things/global/widgets/fields/text_form_field_custom.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/module/group/data/group_fs.dart";
import "package:things/module/group/data/group_repository.dart";
import "package:things/module/need/data/need_definition.dart";
import "package:things/module/thing/data/thing_fs.dart";
import "package:things/module/thing/data/thing_repository.dart";
import "package:things/theme/app_icons.dart";
import "package:things/theme/theme_custom.dart";

/// Editor for selecting Needs from a Group's Need definitions.
///
/// Displays Needs as filter chips with usage count, and allows on-the-fly creation of new Needs.
class NeedsEditor extends DataWidget<Set<String>?, Set<String>> {
  const NeedsEditor({required super.onUpdate, required super.initialValue, required this.groupId, this.onGroupNeedsChanged, super.key});

  /// The Group ID from which to load Need definitions.
  final String groupId;

  /// Callback when the Group's Need definitions are modified (e.g., new Need created).
  /// This allows the parent to update the Group if needed.
  final void Function(Set<NeedDefinition> newNeeds)? onGroupNeedsChanged;

  @override
  State<NeedsEditor> createState() => _NeedsEditorState();
}

class _NeedsEditorState extends State<NeedsEditor> {
  Set<String>? needs;
  bool _hasUserEdited = false;
  bool _isCreatingNeed = false;
  String? _newNeedName;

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
    return ValueListenableBuilder<GroupFS?>(
      valueListenable: GroupRepository().get([widget.groupId]).first,
      builder: (BuildContext context, GroupFS? group, Widget? child) {
        if (group == null) {
          return Center(child: Text(localizedText(context).loading(localizedText(context).group(1))));
        }

        final Set<NeedDefinition> groupNeeds = group.needs;
        final Set<String> selectedNeeds = needs ?? {};

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (groupNeeds.isEmpty && !_isCreatingNeed)
              Text(
                localizedText(context).noNeedsInGroup,
                style: ThemeCustom.textTheme(context).bodyMedium?.copyWith(color: ThemeCustom.colorScheme(context).onSurfaceVariant),
              ),
            if (groupNeeds.isNotEmpty)
              Wrap(
                spacing: ThemeCustom.spaceHorizontal,
                runSpacing: ThemeCustom.spaceVertical,
                crossAxisAlignment: WrapCrossAlignment.center,
                alignment: WrapAlignment.center,
                runAlignment: WrapAlignment.center,
                children: _buildNeedChips(group, groupNeeds, selectedNeeds),
              ),
            const Gap.vertical(),
            if (_isCreatingNeed)
              _buildNewNeedInput(group)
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
      },
    );
  }

  List<Widget> _buildNeedChips(GroupFS group, Set<NeedDefinition> groupNeeds, Set<String> selectedNeeds) {
    // Sort needs by name
    final List<NeedDefinition> sortedNeeds = groupNeeds.toList()
      ..sort((NeedDefinition a, NeedDefinition b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

    return sortedNeeds.map((NeedDefinition need) {
      final int usageCount = _getUsageCount(need.id);
      final bool isSelected = selectedNeeds.contains(need.id);

      return FilterChip(
        selected: isSelected,
        label: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Text(need.nameFormatted),
            if (usageCount > 0) ...<Widget>[
              const Gap.horizontal(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(color: ThemeCustom.colorScheme(context).surfaceContainerHighest, borderRadius: BorderRadius.circular(10)),
                child: Text(usageCount.toString(), style: ThemeCustom.textTheme(context).labelSmall),
              ),
            ],
          ],
        ),
        onSelected: (bool state) {
          final Set<String> newSelectedNeeds = Set<String>.from(selectedNeeds);

          if (state) {
            newSelectedNeeds.add(need.id);
          } else {
            newSelectedNeeds.remove(need.id);
          }

          setState(() {
            needs = newSelectedNeeds;
            _hasUserEdited = true;
          });
          widget.onUpdate(newSelectedNeeds);
        },
      );
    }).toList();
  }

  Widget _buildNewNeedInput(GroupFS group) {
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
        IconButton(icon: const Icon(AppIcons.check), tooltip: localizedText(context).save, onPressed: () => _createNewNeed(group)),
      ],
    );
  }

  Future<void> _createNewNeed(GroupFS group) async {
    final String? trimmedName = _newNeedName?.trimAndSetNullIfEmpty;
    if (trimmedName == null) {
      setState(() {
        _isCreatingNeed = false;
        _newNeedName = null;
      });
      return;
    }

    // Check if a Need with this name already exists (normalized matching)
    final NeedDefinition? existingNeed = group.getNeedByName(trimmedName);
    if (existingNeed != null) {
      // Use the existing Need instead of creating a new one
      final Set<String> newSelectedNeeds = Set<String>.from(needs ?? <String>{});
      newSelectedNeeds.add(existingNeed.id);

      setState(() {
        needs = newSelectedNeeds;
        _hasUserEdited = true;
        _isCreatingNeed = false;
        _newNeedName = null;
      });
      widget.onUpdate(newSelectedNeeds);
      return;
    }

    // Create a new NeedDefinition
    final NeedDefinition newNeed = NeedDefinition(name: trimmedName);
    final Set<NeedDefinition> updatedGroupNeeds = <NeedDefinition>{...group.needs, newNeed};

    // Update the Group with the new Need
    await GroupRepository().set(objects: <GroupFS>{group.copyWith(needs: updatedGroupNeeds)});

    // Notify parent if callback is provided
    widget.onGroupNeedsChanged?.call(updatedGroupNeeds);

    // Add the new Need to the selection
    final Set<String> newSelectedNeeds = Set<String>.from(needs ?? <String>{});
    newSelectedNeeds.add(newNeed.id);

    setState(() {
      needs = newSelectedNeeds;
      _hasUserEdited = true;
      _isCreatingNeed = false;
      _newNeedName = null;
    });
    widget.onUpdate(newSelectedNeeds);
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
