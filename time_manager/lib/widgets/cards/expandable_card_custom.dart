import 'package:flutter/material.dart';
import 'package:time_manager/widgets/cards/card_custom.dart';

class ExpandableCardCustom extends StatefulWidget {
  var child, expandedChild, isExpanded;
  EdgeInsetsGeometry? padding;
  double? collapsedHeight = double.infinity;
  double? collapsedWidth = double.infinity;
  double? expandedHeight = double.infinity;
  double? expandedWidth = double.infinity;

  ExpandableCardCustom(
      {Key? key,
      required this.child,
      this.padding,
      required this.expandedChild,
      required this.isExpanded,
      this.collapsedHeight,
      this.expandedHeight,
      this.collapsedWidth,
      this.expandedWidth})
      : super(key: key);

  @override
  State<ExpandableCardCustom> createState() => _ExpandableCardCustomState();
}

class _ExpandableCardCustomState extends State<ExpandableCardCustom> {
  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: kThemeAnimationDuration,
        curve: Curves.easeInOut,
        height: !widget.isExpanded ? widget.collapsedHeight : widget.expandedHeight,
        width: !widget.isExpanded ? widget.collapsedWidth : widget.expandedWidth,
        child: CardCustom(
          child: !widget.isExpanded ? widget.child : widget.expandedChild,
          innerPadding: widget.padding,
        ));
  }
}
