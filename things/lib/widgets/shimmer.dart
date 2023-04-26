import 'dart:math';
import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:things/theme/theme.dart';
import 'package:things/widgets/gap.dart';

class ShimmerEffect extends StatelessWidget {
  final bool enabled;
  final Widget child;
  final Widget? shimmerWidget;
  final bool fill, fullyRounded;
  final bool animateTransitionToChild;
  final AlignmentGeometry? alignment;

  BorderRadius get shimmerRadius => fullyRounded ? ThemeCustom.borderRadiusFullyRounded : ThemeCustom.borderRadiusStandard;

  const ShimmerEffect(
      {Key? key,
      required this.enabled,
      required this.child,
      this.fill = false,
      this.animateTransitionToChild = true,
      this.shimmerWidget,
      this.fullyRounded = false,
      this.alignment})
      : super(key: key);

  factory ShimmerEffect.lines(
      {Key? key,
      required bool enabled,
      required int lines,
      Widget child = const SizedBox.shrink(),
      double linesHeight = ThemeCustom.spaceVertical * 1.5,
      bool animateTransitionToChild = true,
      Alignment? shimmerAlignment = Alignment.topLeft}) {
    final random = Random();
    return ShimmerEffect(
      key: key,
      enabled: enabled,
      animateTransitionToChild: animateTransitionToChild,
      alignment: shimmerAlignment,
      shimmerWidget: Column(
        children: List.generate(lines * 2 - 1, (index) {
          if (index % 2 == 0) return const Gap.vertical();
          return Row(
            children: [
              Flexible(
                  flex: 1 + random.nextInt(10),
                  child: ClipRRect(
                    borderRadius: ThemeCustom.borderRadiusFullyRounded,
                    child: Container(decoration: BoxDecoration(borderRadius: ThemeCustom.borderRadiusFullyRounded, color: Colors.black), height: linesHeight, width: double.infinity),
                  )),
              Flexible(flex: 2 + random.nextInt(9), child: Container()),
            ],
          );
        }),
      ),
      child: child,
    );
  }

  factory ShimmerEffect.filledChild(
      {Key? key, required bool enabled, bool animateTransitionToChild = true, Widget? widgetToShimmer, bool fullyRounded = false, Alignment? shimmerAlignment}) {
    return ShimmerEffect(
      enabled: enabled,
      animateTransitionToChild: animateTransitionToChild,
      alignment: shimmerAlignment,
      child: SizedBox.expand(child: widgetToShimmer ?? Container(color: Colors.black)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FadeIn(
      duration: kThemeAnimationDuration,
      child: AnimatedSwitcher(
        layoutBuilder: (Widget? currentChild, List<Widget> previousChildren) {
          return Stack(
            alignment: alignment ?? Alignment.center,
            children: <Widget>[
              ...previousChildren,
              if (currentChild != null) currentChild,
            ],
          );
        },
        duration: animateTransitionToChild ? kThemeAnimationDuration * 2 : Duration.zero,
        child: !enabled
            ? child
            : Shimmer.fromColors(
                baseColor: ThemeCustom.colorScheme(context).surfaceVariant,
                highlightColor: ThemeCustom.colorScheme(context).surfaceVariant.withOpacity(0.35),
                child: Container(
                  child: shimmerWidget ??
                      ClipRRect(
                        borderRadius: shimmerRadius,
                        child: fill
                            ? Container(
                                decoration: BoxDecoration(borderRadius: shimmerRadius, color: Colors.black),
                                child: child,
                              )
                            : child,
                      ),
                ),
              ),
      ),
    );
  }
}
