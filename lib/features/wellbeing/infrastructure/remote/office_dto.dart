/// Space as returned by POST offices (OfficeResource).
class OfficeDto {
  /// Creates the DTO.
  const OfficeDto({
    required this.id,
    required this.name,
    this.area,
    required this.address,
    required this.floor,
    this.reference,
    required this.active,
  });

  /// Reads the DTO from its JSON.
  factory OfficeDto.fromJson(Map<String, dynamic> json) {
    return OfficeDto(
      id: (json['id'] as num).toInt(),
      name: json['name'] as String,
      area: json['area'] as String?,
      address: json['address'] as String? ?? '',
      floor: json['floor'] as String? ?? '',
      reference: json['reference'] as String?,
      active: json['active'] as bool? ?? true,
    );
  }

  final int id;
  final String name;
  final String? area;
  final String address;
  final String floor;
  final String? reference;
  final bool active;
}
