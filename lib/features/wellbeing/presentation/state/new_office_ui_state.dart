const Object _keep = Object();

/// Options of the "Área" field of the new space form.
const List<String> officeAreaOptions = <String>['Oficina', 'Almacén', 'Tienda', 'Sala de reuniones', 'Planta', 'Otro'];

/// State of the new space form.
///
/// [createdOfficeId] is set once the space was created; the screen then opens its detail.
class NewOfficeUiState {
  /// Creates the state.
  const NewOfficeUiState({
    this.name = '',
    this.area,
    this.address = '',
    this.floor = '',
    this.reference = '',
    this.nameError,
    this.addressError,
    this.floorError,
    this.errorMessage,
    this.isSubmitting = false,
    this.createdOfficeId,
  });

  final String name;
  final String? area;
  final String address;
  final String floor;
  final String reference;
  final String? nameError;
  final String? addressError;
  final String? floorError;
  final String? errorMessage;
  final bool isSubmitting;
  final int? createdOfficeId;

  /// True when the required fields are filled and nothing is being sent.
  bool get canSubmit => !isSubmitting && name.trim().isNotEmpty && address.trim().isNotEmpty && floor.trim().isNotEmpty;

  /// Copy with the given values replaced.
  NewOfficeUiState copyWith({
    String? name,
    Object? area = _keep,
    String? address,
    String? floor,
    String? reference,
    Object? nameError = _keep,
    Object? addressError = _keep,
    Object? floorError = _keep,
    Object? errorMessage = _keep,
    bool? isSubmitting,
    Object? createdOfficeId = _keep,
  }) {
    return NewOfficeUiState(
      name: name ?? this.name,
      area: identical(area, _keep) ? this.area : area as String?,
      address: address ?? this.address,
      floor: floor ?? this.floor,
      reference: reference ?? this.reference,
      nameError: identical(nameError, _keep) ? this.nameError : nameError as String?,
      addressError: identical(addressError, _keep) ? this.addressError : addressError as String?,
      floorError: identical(floorError, _keep) ? this.floorError : floorError as String?,
      errorMessage: identical(errorMessage, _keep) ? this.errorMessage : errorMessage as String?,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      createdOfficeId: identical(createdOfficeId, _keep) ? this.createdOfficeId : createdOfficeId as int?,
    );
  }
}
