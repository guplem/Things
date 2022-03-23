import 'package:flutter/material.dart';
import 'package:time_manager/widgets/card_custom.dart';

class ExpandableCard extends StatefulWidget {
  var child, expandedChild, isExpanded;
  double? collapsedHeight = double.infinity;
  double? collapsedWidth = double.infinity;
  double? expandedHeight = double.infinity;
  double? expandedWidth = double.infinity;

  ExpandableCard(
      {Key? key,
      required this.child,
      required this.expandedChild,
      required this.isExpanded,
      this.collapsedHeight,
      this.expandedHeight,
      this.collapsedWidth,
      this.expandedWidth})
      : super(key: key);

  @override
  State<ExpandableCard> createState() => _ExpandableCardState();
}

class _ExpandableCardState extends State<ExpandableCard> {
  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: kThemeAnimationDuration,
        curve: Curves.easeInOut,
        height: !widget.isExpanded ? widget.collapsedHeight : widget.expandedHeight,
        width: !widget.isExpanded ? widget.collapsedWidth : widget.expandedWidth,
        child: CardCustom(
          child: !widget.isExpanded ? widget.child : widget.expandedChild,
        ));
  }
}
