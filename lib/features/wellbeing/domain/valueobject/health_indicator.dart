/// Health level of an environmental condition, from the best to the worst.
enum HealthIndicator {
  optimal(1),
  acceptable(2),
  poor(3),
  hazardous(4);

  const HealthIndicator(this.severity);

  /// Position of the level, where a higher number is a worse condition.
  final int severity;

  /// True when this level is worse than [other], or when [other] is unknown.
  bool isWorseThan(HealthIndicator? other) => other == null || severity > other.severity;

  /// The worst level of [indicators], or null when none is known.
  static HealthIndicator? worstOf(Iterable<HealthIndicator?> indicators) {
    HealthIndicator? worst;
    for (final HealthIndicator? indicator in indicators) {
      if (indicator != null && indicator.isWorseThan(worst)) worst = indicator;
    }
    return worst;
  }
}
