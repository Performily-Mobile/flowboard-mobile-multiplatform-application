import 'package:flutter/material.dart';
import 'package:flowboard/core/designsystem/theme/app_colors.dart';
import 'package:flowboard/features/wellbeing/domain/valueobject/health_indicator.dart';

/// Colors of the health indicators, the same as the Android app.
///
/// The chips keep dark text over these light fills, so they read in both themes.
class WellbeingColors {
  const WellbeingColors._();

  static const Color optimal = AppColors.activeContainer;
  static const Color acceptable = Color(0xFFF6D186);
  static const Color poor = Color(0xFFF3B867);
  static const Color hazardous = AppColors.errorContainer;
  static const Color noData = AppColors.surfaceContainerHigh;

  static const Color staleBanner = AppColors.pendingContainer;
  static const Color onStaleBanner = Color(0xFF5C3B00);
  static const Color dangerBanner = AppColors.errorContainer;
  static const Color onDangerBanner = Color(0xFF8C1D18);

  static const Color chartNormal = Color(0xFF39608F);
  static const Color chartPoor = Color(0xFFC04A00);
  static const Color chartHazardous = Color(0xFFBA1A1A);

  /// Fill of the chip of [indicator]; grey when there is no indicator.
  static Color container(HealthIndicator? indicator) => switch (indicator) {
        HealthIndicator.optimal => optimal,
        HealthIndicator.acceptable => acceptable,
        HealthIndicator.poor => poor,
        HealthIndicator.hazardous => hazardous,
        null => noData,
      };

  /// Color of the bar of a day in the history chart.
  static Color chartBar(HealthIndicator? indicator) => switch (indicator) {
        HealthIndicator.poor => chartPoor,
        HealthIndicator.hazardous => chartHazardous,
        _ => chartNormal,
      };
}
