import 'package:flowboard/features/wellbeing/domain/valueobject/office_location.dart';

/// Workspace of the organization whose environmental conditions are measured.
///
/// The [area] is free text (for example "Almacén"), so Wellbeing does not depend on Workspace.
class Office {
  /// Creates the office.
  const Office({
    required this.id,
    required this.name,
    this.area,
    required this.location,
    required this.active,
  });

  final int id;
  final String name;
  final String? area;
  final OfficeLocation location;
  final bool active;
}
