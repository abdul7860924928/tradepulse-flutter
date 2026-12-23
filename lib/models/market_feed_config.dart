
enum FeedSpeedPreset {
  calm(
    label: 'Calm',
    ticksPerStockPerSec: 0.5,
    description: '5 ticks/sec total',
  ),
  normal(
    label: 'Normal',
    ticksPerStockPerSec: 1.0,
    description: '10 ticks/sec total',
  ),
  fast(
    label: 'Fast',
    ticksPerStockPerSec: 2.5,
    description: '25 ticks/sec total',
  ),
  stress(
    label: 'Stress',
    ticksPerStockPerSec: 6.0,
    description: '60 ticks/sec total',
  );

  const FeedSpeedPreset({
    required this.label,
    required this.ticksPerStockPerSec,
    required this.description,
  });

  final String label;
  final double ticksPerStockPerSec;
  final String description;
}
