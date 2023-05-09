import "package:flutter/material.dart";
import "package:things/data_widget.dart";
import "package:things/flutter_essentials/library.dart";
import "package:things/theme/theme.dart";

class RejectionReason extends StatefulWidget {
  final Image image;
  final String explanation, title;

  final DataWidget child;
  final String? selectedText;

  const RejectionReason({
    Key? key,
    required this.image,
    this.explanation = "",
    required this.title,
    required this.child,
    this.selectedText,
  }) : super(key: key);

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
            onTap: () => setState(() => selected = !selected),
            leading: Image(image: widget.image.image),
            trailing: Icon(selected ? Icons.expand_less_rounded : Icons.expand_more_rounded),
            selected: selected,
          ),
          if (selected) const Divider(height: 0),
          if (selected && widget.selectedText != null)
            Padding(
              padding: ThemeCustom.paddingStandard,
              child: Row(
                children: [Text(widget.selectedText!), const Spacer()],
              ),
            ),
          if (selected)
            Padding(
              padding: ThemeCustom.paddingStandard,
              child: widget.child,
            ),
        ],
      ),
    );

    // return ElevatedCard(
    //     //padding: EdgeInsets.all(0),
    //     child: Padding(
    //   padding: CustomTheme.paddingInnerCard,
    //   // const EdgeInsets.fromLTRB(CustomTheme.spaceHorizontal / 2, 0, CustomTheme.spaceHorizontal / 2, CustomTheme.spaceVertical / 2),
    //   child: SizedBox(
    //     width: MediaQuery.of(context).size.width / 3.5,
    //     child: Column(
    //       crossAxisAlignment: CrossAxisAlignment.center,
    //       children: [
    //         Padding(
    //           padding: CustomTheme.paddingHorizontal.copyWith(bottom: CustomTheme.spaceVertical / 2),
    //           child: Image(image: image.image),
    //         ),
    //         Text(
    //           title,
    //           textAlign: TextAlign.center,
    //         ),
    //         const SizedBox(height: CustomTheme.spaceVertical / 2.5),
    //         OutlinedButton(onPressed: () => onButtonPressed(), child: Text(explanation)),
    //       ],
    //     ),
    //   ),
    // ));
  }
}
