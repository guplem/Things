import "package:flutter/material.dart";
import "package:things/feature/group/model/group_fs.dart";
import "package:things/l10n/wrapper.dart";
import "package:things/theme/theme.dart";


class SelectableGroupInListPreview extends StatelessWidget {
  final GroupFS group;
  final bool selected;
  final Function? onButtonPressed;
  final bool canBeAltered;

  const SelectableGroupInListPreview({required this.group, Key? key, required this.selected, required this.onButtonPressed, this.canBeAltered = true}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: ThemeCustom.spaceHorizontal, right: ThemeCustom.spaceHorizontal * 0.2, top: ThemeCustom.spaceVertical, bottom: 0),
      child: Row(
        children: [
          //TODO: Instead of row with padding this could be a ListTile (with leading, trail, padding, ...)
          Text((group.name ?? group.description) ?? "${localizedText(context).no} ${localizedText(context).thing(1).toLowerCase()} ${localizedText(context).name.toLowerCase()}"),
          const Spacer(),
          IconButton(
            onPressed: !canBeAltered || onButtonPressed == null ? null : () => onButtonPressed!(),
            icon: selected ? const Icon(Icons.radio_button_checked_rounded) : const Icon(Icons.radio_button_unchecked_rounded),
          ),
        ],
      ),
    );
  }
}
