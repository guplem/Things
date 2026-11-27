import "package:flutter/material.dart";
import "package:flutter_svg/flutter_svg.dart";
import "package:things/global/widgets/data_widget.dart";
import "package:things/module/rejection/rejection_icon.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/theme/app_icons.dart";
import "package:things/theme/theme_custom.dart";

class RejectionReason extends StatefulWidget {
  final RejectionIcon icon;
  final String explanation, title;

  final DataWidget child;
  final String? selectedText;

  const RejectionReason({super.key, required this.icon, this.explanation = "", required this.title, required this.child, this.selectedText});

  @override
  State<RejectionReason> createState() => _RejectionReasonState();
}

class _RejectionReasonState extends State<RejectionReason> {
  bool selected = false;

  @override
  Widget build(BuildContext context) {
    return ElevatedCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          ListTile(
            horizontalTitleGap: ThemeCustom.spaceHorizontal,
            // Space between leading and title/subtitle
            minVerticalPadding: 0,
            // Space between title/subtitle and top/bottom edges
            minLeadingWidth: 0,
            // Minimum size of the leading widget
            contentPadding: ThemeCustom.paddingInnerCard,
            // Padding around the card ListTile
            title: Text(widget.title),
            subtitle: widget.explanation.isNullOrEmpty ? null : Text(widget.explanation),
            onTap: () => setState(() => selected = true /*!selected*/), // Removed to prevent the edits from going away
            // The SVG takes every colour from currentColor, so the theme (light or dark) paints it.
            leading: SvgPicture.asset(
              widget.icon.asset,
              width: 56,
              height: 56,
              theme: SvgTheme(currentColor: ThemeCustom.colorScheme(context).primary),
            ),
            trailing: Icon(selected ? AppIcons.collapse : AppIcons.expand),
            selected: selected,
          ),
          if (selected) const Divider(height: 0),
          if (selected && widget.selectedText != null)
            Padding(
              padding: ThemeCustom.paddingStandard,
              child: Row(children: [Text(widget.selectedText!), const Spacer()]),
            ),
          if (selected) Padding(padding: ThemeCustom.paddingStandard, child: widget.child),
        ],
      ),
    );
  }
}
