/// Why a Thing cannot be done at a given moment.
///
/// `ThingFS.blockReason` checks these in the order they are declared here and
/// returns the first that applies.
enum ThingBlockReason {
  /// The start date is still in the future.
  startDate,

  /// The Thing has been deleted.
  deletion,

  /// The moment is outside the Thing's weekly schedule.
  schedule,

  /// The available time is shorter than the Thing's minimum duration.
  time,

  /// The next execution is after the moment (for example, a wait period after the last completion).
  nextExecution,

  /// The Thing is fully finished.
  completion,

  /// The Thing was rejected in the last 15 minutes.
  recentRejection,

  /// A Thing that this Thing depends on is not finished.
  dependency,
}
