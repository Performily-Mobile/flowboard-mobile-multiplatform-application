/// Environmental metrics measured by a device, with their unit and physical range.
///
/// The ranges are the same ones the backend validates.
enum MetricType {
  temperature(label: 'Temperatura', shortLabel: 'Temperatura', unit: '°C', physicalMin: -50, physicalMax: 80),
  illumination(label: 'Iluminación', shortLabel: 'Iluminación', unit: 'lx', physicalMin: 0, physicalMax: 100000),
  airQuality(label: 'Calidad del aire (CO₂)', shortLabel: 'Aire', unit: 'ppm', physicalMin: 0, physicalMax: 5000);

  const MetricType({
    required this.label,
    required this.shortLabel,
    required this.unit,
    required this.physicalMin,
    required this.physicalMax,
  });

  /// Full name of the metric.
  final String label;

  /// Short name used in tiles and selectors.
  final String shortLabel;

  /// Unit of the values.
  final String unit;

  /// Lowest value the sensors can report.
  final double physicalMin;

  /// Highest value the sensors can report.
  final double physicalMax;

  /// True when [value] is inside the physical range of the metric.
  bool isWithinPhysicalRange(double value) => value >= physicalMin && value <= physicalMax;
}
