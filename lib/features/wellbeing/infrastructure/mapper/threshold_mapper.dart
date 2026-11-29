import 'package:flowboard/features/wellbeing/domain/entity/metric_threshold.dart';
import 'package:flowboard/features/wellbeing/domain/valueobject/health_indicator.dart';
import 'package:flowboard/features/wellbeing/domain/valueobject/metric_type.dart';
import 'package:flowboard/features/wellbeing/domain/valueobject/threshold_range.dart';
import 'package:flowboard/features/wellbeing/infrastructure/mapper/wellbeing_enum_mapper.dart';
import 'package:flowboard/features/wellbeing/infrastructure/remote/metric_threshold_dto.dart';
import 'package:flowboard/features/wellbeing/infrastructure/remote/threshold_range_dto.dart';

/// Translates the thresholds between the API and the domain.
class ThresholdMapper {
  const ThresholdMapper._();

  /// Domain threshold of [dto], or null when the metric is unknown to the app.
  static MetricThreshold? toDomain(MetricThresholdDto dto) {
    final MetricType? metricType = WellbeingEnumMapper.metricType(dto.metricType);
    if (metricType == null) return null;
    final List<ThresholdRange> ranges = <ThresholdRange>[
      for (final ThresholdRangeDto range in dto.ranges)
        if (WellbeingEnumMapper.indicator(range.indicator) case final HealthIndicator indicator)
          ThresholdRange(indicator: indicator, minValue: range.minValue, maxValue: range.maxValue),
    ];
    return MetricThreshold(id: dto.id, officeId: dto.officeId, metricType: metricType, ranges: ranges);
  }

  /// Ranges of the body of PUT offices/{id}/thresholds/{metricType}.
  static List<ThresholdRangeDto> toRequest(List<ThresholdRange> ranges) {
    return ranges
        .map((ThresholdRange range) => ThresholdRangeDto(
              indicator: WellbeingEnumMapper.indicatorName(range.indicator),
              minValue: range.minValue,
              maxValue: range.maxValue,
            ))
        .toList();
  }
}
