/// The original icons of the rejection page, one per reason a Thing was rejected.
/// Each file is a hand-written SVG that takes its colours from `currentColor`, so the
/// app paints it with the theme (see `RejectionReason`).
enum RejectionIcon {
  need,
  dependency,
  time,
  schedule,
  frequency,
  importance,
  status;

  String get asset => "assets/icons/rejection_$name.svg";
}
