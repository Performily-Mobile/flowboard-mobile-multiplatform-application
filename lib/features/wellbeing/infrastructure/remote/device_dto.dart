/// Device as returned by the API (DeviceResource).
class DeviceDto {
  /// Creates the DTO.
  const DeviceDto({
    required this.id,
    required this.code,
    required this.supportedMetrics,
    required this.status,
    this.officeId,
    this.lastReadingAt,
  });

  /// Reads the DTO from its JSON.
  factory DeviceDto.fromJson(Map<String, dynamic> json) {
    return DeviceDto(
      id: (json['id'] as num).toInt(),
      code: json['code'] as String,
      supportedMetrics: (json['supportedMetrics'] as List<dynamic>? ?? const <dynamic>[])
          .map((dynamic item) => item as String)
          .toList(),
      status: json['status'] as String? ?? '',
      officeId: (json['officeId'] as num?)?.toInt(),
      lastReadingAt: json['lastReadingAt'] as String?,
    );
  }

  final int id;
  final String code;
  final List<String> supportedMetrics;
  final String status;
  final int? officeId;
  final String? lastReadingAt;
}
