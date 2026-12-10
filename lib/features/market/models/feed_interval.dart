/// Supported market-feed update intervals shown in the Market controls.
enum FeedInterval {
  /// Default 1.5-second update interval.
  normal(label: '1.5s', duration: Duration(milliseconds: 1500)),

  /// Faster 500-millisecond update interval.
  fast(label: '500ms', duration: Duration(milliseconds: 500)),

  /// High-frequency 200-millisecond update interval.
  stress(label: '200ms', duration: Duration(milliseconds: 200));

  /// Creates an interval with its visible [label] and timer [duration].
  const FeedInterval({required this.label, required this.duration});

  /// Compact label displayed by the Market segmented control.
  final String label;

  /// Delay between generated market ticks.
  final Duration duration;
}
