/// The importance levels of the app, with their exact stored values.
///
/// The app's importance slider goes from 0 to 1 in 3 divisions, so it stores exactly these four values.
/// The names follow the app's English labels.
enum ImportanceLevel {
  negligible(0),
  desirable(1 / 3),
  mandatory(2 / 3),
  critical(1);

  const ImportanceLevel(this.value);

  /// The stored importance of this level.
  final double value;

  /// The level whose label the app shows for [importance]. The app uses these limits (`importance_helper.dart`).
  static ImportanceLevel of(double importance) {
    if (importance < 0.25) return negligible;
    if (importance < 0.5) return desirable;
    if (importance < 0.75) return mandatory;
    return critical;
  }
}
