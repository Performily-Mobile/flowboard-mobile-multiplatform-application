/// Body of POST offices.
class CreateOfficeRequestDto {
  /// Creates the body.
  const CreateOfficeRequestDto({
    required this.name,
    this.area,
    required this.address,
    required this.floor,
    this.reference,
  });

  final String name;
  final String? area;
  final String address;
  final String floor;
  final String? reference;

  /// JSON of the body.
  Map<String, dynamic> toJson() => <String, dynamic>{
        'name': name,
        'area': area,
        'address': address,
        'floor': floor,
        'reference': reference,
      };
}
