import "dart:math" as math;

import "package:flutter/animation.dart";

/// A custom elastic curve that creates a spring-like bounce effect.
///
/// This curve overshoots the target value and then settles back,
/// creating a natural "springy" animation feel.
///
/// The [period] parameter controls the duration of the oscillation.
/// A smaller value creates faster, tighter oscillations, while
/// a larger value creates slower, wider oscillations.
///
/// Example:
/// ```dart
/// AnimatedContainer(
///   duration: const Duration(milliseconds: 500),
///   curve: const ElasticCurve(period: 0.4),
///   // ...
/// )
/// ```
class ElasticCurve extends Curve {
  /// The duration of the oscillation.
  ///
  /// Defaults to 0.4. A smaller value creates faster oscillations.
  final double period;

  /// Creates an [ElasticCurve] with the given [period].
  const ElasticCurve({this.period = 0.4});

  @override
  double transformInternal(double t) {
    double s = period / 4.0;
    return math.pow(2.0, -10 * t) * math.sin((t - s) * (math.pi * 2.0) / period) + 1.0;
  }
}
