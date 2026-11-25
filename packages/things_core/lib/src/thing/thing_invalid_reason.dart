/// Why a Thing cannot be saved. `ThingFS.invalidReason` checks these in the order they are declared here.
enum ThingInvalidReason {
  /// The Thing has neither a name nor a description.
  nameOrDescriptionRequired,

  /// A dependency must be fully finished, but the required Thing can never be fully finished (for example, it repeats forever).
  incompatibleDependencies,

  /// The Thing depends on itself through other Things.
  circularDependencies,
}
