/// Location of a workspace.
///
/// [reference] is an optional hint, for example "Nave 2".
class OfficeLocation {
  /// Creates the location.
  const OfficeLocation({required this.address, required this.floor, this.reference});

  final String address;
  final String floor;
  final String? reference;

  /// "Sede Callao · Piso 3", as shown below the name of the space.
  String get summary => '$address · Piso $floor';
}
