import 'dart:math' as math;

/// Wait before the next attempt after [delayFor] failures in a row:
/// [base], 2 × [base], 4 × [base] ... capped at [max].
///
/// ±20% random jitter keeps many clients that lost the network at the same
/// moment from all retrying at the same second.
class ExponentialBackoff {
  ExponentialBackoff({
    required this.base,
    required this.max,
    math.Random? random,
  }) : _random = random ?? math.Random();

  final Duration base;
  final Duration max;
  final math.Random _random;

  Duration delayFor(int failures) {
    if (failures <= 0) return Duration.zero;
    final exponent = math.min(failures - 1, 20);
    final raw = math.min(
      base.inMilliseconds * math.pow(2, exponent),
      max.inMilliseconds.toDouble(),
    );
    final jitter = 0.8 + _random.nextDouble() * 0.4;
    return Duration(milliseconds: (raw * jitter).round());
  }
}
